"use server";

import { MembershipRole, PaymentMode, Prisma } from "@prisma/client";
import { revalidatePath } from "next/cache";
import { z } from "zod";

import { prisma } from "@/lib/prisma";
import { getMutationWorkspace } from "@/lib/workspace";

export type PaymentModeActionState = {
  status: "idle" | "error" | "success";
  message: string;
};

const updatePaymentModesSchema = z.object({
  modes: z.array(z.object({
    mode: z.enum(["CASH", "MOMO", "CHEQUE", "BANK_TRANSFER", "OTHER"]),
    customName: z.string().max(50).nullable().optional(),
    enabled: z.boolean(),
    displayOrder: z.number().int().min(0),
  })),
});

export async function updatePaymentModes(_state: PaymentModeActionState, formData: FormData): Promise<PaymentModeActionState> {
  const modesJson = formData.get("modes");
  const parsed = updatePaymentModesSchema.safeParse({
    modes: typeof modesJson === "string" ? JSON.parse(modesJson) : [],
  });

  if (!parsed.success) {
    return { status: "error", message: "Invalid payment modes configuration." };
  }

  const { organization, membership } = await getMutationWorkspace(formData, {
    allowedRoles: [MembershipRole.OWNER],
    operation: "change",
  });

  try {
    await prisma.$transaction(async (tx) => {
      await tx.$queryRaw`SELECT "id" FROM "Organization" WHERE "id" = ${organization.id} FOR UPDATE`;

      for (const modeConfig of parsed.data.modes) {
        const mode = modeConfig.mode as PaymentMode;
        await tx.paymentModeSetting.upsert({
          where: { organizationId_mode: { organizationId: organization.id, mode } },
          update: {
            customName: modeConfig.customName ?? null,
            enabled: modeConfig.enabled,
            displayOrder: modeConfig.displayOrder,
            updatedAt: new Date(),
          },
          create: {
            organizationId: organization.id,
            mode,
            customName: modeConfig.customName ?? null,
            enabled: modeConfig.enabled,
            displayOrder: modeConfig.displayOrder,
          },
        });
      }

      await tx.auditLog.create({
        data: {
          organizationId: organization.id,
          actorId: membership.userId,
          action: "settings.payment_modes_updated",
          entityType: "PaymentModeSetting",
          details: { modes: parsed.data.modes },
        },
      });
    });

    revalidatePath("/settings/payment-modes");
    return { status: "success", message: "Payment modes updated successfully." };
  } catch (error) {
    console.error("Failed to update payment modes:", error);
    return { status: "error", message: "Failed to update payment modes. Please try again." };
  }
}
