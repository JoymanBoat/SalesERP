"use server";

import { MembershipRole } from "@prisma/client";
import { revalidatePath } from "next/cache";
import { z } from "zod";

import { prisma } from "@/lib/prisma";
import { getMutationWorkspace } from "@/lib/workspace";

export type CompanyActionState = { status: "idle" | "error" | "success"; message: string };

const companySchema = z.object({
  name: z.string().trim().min(1, "Enter a company name.").max(120),
  address: z.string().trim().max(250),
  phone: z.string().trim().max(40),
  email: z.union([z.literal(""), z.string().trim().email("Enter a valid company email.").max(254)]),
  taxId: z.string().trim().max(80),
});

export async function saveCompany(
  _state: CompanyActionState,
  formData: FormData,
): Promise<CompanyActionState> {
  const parsed = companySchema.safeParse({
    name: formData.get("name"),
    address: formData.get("address"),
    phone: formData.get("phone"),
    email: formData.get("email"),
    taxId: formData.get("taxId"),
  });
  if (!parsed.success) return { status: "error", message: parsed.error.issues[0]?.message ?? "Check the company details." };

  const { organization, membership } = await getMutationWorkspace(formData, { feature: "pos", operation: "change" });
  if (membership.role !== MembershipRole.OWNER) return { status: "error", message: "Only an owner can update company information." };

  const file = formData.get("logo");
  const removeLogo = formData.get("removeLogo") === "on";
  if (file !== null && !(file instanceof File)) return { status: "error", message: "Choose a PNG or JPEG logo." };
  if (file instanceof File && file.size > 256_000) return { status: "error", message: "The logo must be at most 256 KB." };
  if (file instanceof File && file.size > 0 && removeLogo) return { status: "error", message: "Choose either a new logo or remove the current logo." };

  let logo: Uint8Array<ArrayBuffer> | undefined;
  let logoType: string | undefined;
  if (file instanceof File && file.size > 0) {
    logo = new Uint8Array(await file.arrayBuffer());
    const png = [137, 80, 78, 71, 13, 10, 26, 10].every((byte, index) => logo?.[index] === byte);
    const jpeg = logo.length >= 3 && logo[0] === 255 && logo[1] === 216 && logo[2] === 255;
    if (!png && !jpeg) return { status: "error", message: "The logo must be a PNG or JPEG image." };
    logoType = png ? "image/png" : "image/jpeg";
  }
  const details = {
    address: parsed.data.address || null,
    phone: parsed.data.phone || null,
    email: parsed.data.email || null,
    taxId: parsed.data.taxId || null,
  };
  const logoUpdate = removeLogo ? { logo: null, logoType: null } : logo && logoType ? { logo, logoType } : {};

  try {
    await prisma.$transaction(async (transaction) => {
      const owner = await transaction.organizationMembership.findFirst({
        where: { organizationId: organization.id, userId: membership.userId, role: MembershipRole.OWNER },
        select: { id: true },
      });
      if (!owner) throw new Error("COMPANY_ACTOR_NOT_OWNER");
      await transaction.organization.update({ where: { id: organization.id }, data: { name: parsed.data.name } });
      await transaction.organizationProfile.upsert({
        where: { organizationId: organization.id },
        create: { organizationId: organization.id, ...details, ...logoUpdate },
        update: { ...details, ...logoUpdate },
      });
      await transaction.auditLog.create({
        data: {
          organizationId: organization.id,
          actorId: membership.userId,
          action: "organization.profile_updated",
          entityType: "Organization",
          entityId: organization.id,
          details: { logoChanged: Boolean(logo) || removeLogo },
        },
      });
    });
    revalidatePath("/settings/company");
    revalidatePath("/settings");
    return { status: "success", message: "Company information saved." };
  } catch (error) {
    if (error instanceof Error && error.message === "COMPANY_ACTOR_NOT_OWNER") {
      return { status: "error", message: "Your owner access is no longer available." };
    }
    console.error("Company information save failed.", error);
    return { status: "error", message: "Company information could not be saved. Please try again." };
  }
}
