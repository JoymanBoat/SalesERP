"use server";

import { MembershipRole } from "@prisma/client";
import { revalidatePath } from "next/cache";
import { z } from "zod";

import { prisma } from "@/lib/prisma";
import { getMutationWorkspace } from "@/lib/workspace";

export type PackagingTypeState = { status: "idle" | "error" | "success"; message: string };

const inputSchema = z.object({
  kind: z.enum(["UNIT", "PACKAGE"]),
  name: z.string().trim().min(1, "Enter a type name.").max(40).transform((value) => value.toLowerCase()),
  enabled: z.enum(["true", "false"]),
});

export async function savePackagingType(_previous: PackagingTypeState, formData: FormData): Promise<PackagingTypeState> {
  const parsed = inputSchema.safeParse({
    kind: formData.get("kind"),
    name: formData.get("name"),
    enabled: formData.get("enabled"),
  });
  if (!parsed.success) return { status: "error", message: parsed.error.issues[0]?.message ?? "Check the type details." };
  const { organization, membership } = await getMutationWorkspace(formData, { feature: "inventory", operation: "change" });
  if (membership.role !== MembershipRole.OWNER) return { status: "error", message: "Only an organization owner can manage packaging types." };

  const { kind, name } = parsed.data;
  const enabled = parsed.data.enabled === "true";
  try {
    await prisma.$transaction(async (transaction) => {
      const owner = await transaction.organizationMembership.findFirst({
        where: { organizationId: organization.id, userId: membership.userId, role: MembershipRole.OWNER },
        select: { id: true },
      });
      if (!owner) throw new Error("PACKAGING_OWNER_UNAVAILABLE");
      const option = await transaction.packagingType.upsert({
        where: { organizationId_kind_name: { organizationId: organization.id, kind, name } },
        create: { organizationId: organization.id, kind, name, enabled },
        update: { enabled },
      });
      await transaction.auditLog.create({
        data: {
          organizationId: organization.id,
          actorId: membership.userId,
          action: enabled ? "packaging_type.enabled" : "packaging_type.disabled",
          entityType: "PackagingType",
          entityId: option.id,
          details: { kind, name, enabled },
        },
      });
    });
    revalidatePath("/settings/packaging");
    revalidatePath("/products");
    return { status: "success", message: enabled ? "Type is available in the catalog." : "Type disabled for new selections." };
  } catch (error) {
    if (error instanceof Error && error.message === "PACKAGING_OWNER_UNAVAILABLE") return { status: "error", message: "Your owner access is no longer available." };
    console.error("Packaging type save failed.", error);
    return { status: "error", message: "The type could not be saved. Please try again." };
  }
}
