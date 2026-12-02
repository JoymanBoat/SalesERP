"use server";

import { revalidatePath } from "next/cache";
import { z } from "zod";

import { isCalendarDate } from "@/lib/calendar-date";
import { canManagePricing } from "@/lib/permissions";
import { prisma } from "@/lib/prisma";
import { getTaxSchedule } from "@/lib/tax-schedule";
import { taxScheduleWithinLimit } from "@/lib/tax";
import { getMutationWorkspace } from "@/lib/workspace";

export type CustomTaxActionState = { status: "idle" | "error" | "success"; message: string };
const date = z.string().refine((value) => isCalendarDate(value) && value >= "0100-01-01", "Enter a valid date.");
const createSchema = z.object({
  name: z.string().trim().min(1, "Enter a tax name.").max(80),
  rate: z.string().trim().regex(/^(?:0|[1-9]\d{0,2})(?:\.\d{1,2})?$/, "Enter a rate with up to two decimal places.").refine((value) => Number(value) <= 100, "Rate cannot exceed 100%."),
  effectiveFrom: date,
});
const endSchema = z.object({ id: z.string().cuid(), endsBefore: date });

export async function createCustomTax(_state: CustomTaxActionState, formData: FormData): Promise<CustomTaxActionState> {
  const parsed = createSchema.safeParse({ name: formData.get("name"), rate: formData.get("rate"), effectiveFrom: formData.get("effectiveFrom") });
  if (!parsed.success) return { status: "error", message: parsed.error.issues[0]?.message ?? "Check the tax details." };
  const { organization, membership } = await getMutationWorkspace(formData, { feature: "pos", operation: "change" });
  if (!canManagePricing(membership.role)) return { status: "error", message: "Only an owner or manager can manage taxes." };
  if (["vat", "nhil", "getfund"].includes(parsed.data.name.toLowerCase())) {
    return { status: "error", message: "Use the existing controls for VAT, NHIL and GETFund." };
  }
  try {
    await prisma.$transaction(async (transaction) => {
      await transaction.$queryRaw`SELECT "id" FROM "Organization" WHERE "id" = ${organization.id} FOR UPDATE`;
      const schedule = await getTaxSchedule(transaction, organization.id);
      if (schedule.custom.some((tax) => tax.name.toLowerCase() === parsed.data.name.toLowerCase() && (!tax.endsBefore || (tax.endsBefore > tax.effectiveFrom && tax.endsBefore > parsed.data.effectiveFrom)))) {
        throw new Error("TAX_NAME_OVERLAP");
      }
      const created = await transaction.customTaxSetting.create({
        data: {
          organizationId: organization.id, name: parsed.data.name, rate: parsed.data.rate,
          effectiveFrom: new Date(`${parsed.data.effectiveFrom}T00:00:00.000Z`), createdById: membership.userId,
        },
      });
      schedule.custom.push({ id: created.id, name: parsed.data.name, rate: parsed.data.rate, effectiveFrom: parsed.data.effectiveFrom, endsBefore: null });
      if (!taxScheduleWithinLimit(schedule.history, schedule.custom)) throw new Error("TAX_SCHEDULE_LIMIT");
      await transaction.auditLog.create({ data: {
        organizationId: organization.id, actorId: membership.userId, action: "organization.custom_tax_created",
        entityType: "CustomTaxSetting", entityId: created.id, details: parsed.data,
      } });
    });
    revalidatePath("/settings");
    revalidatePath("/settings/taxes");
    revalidatePath("/pos");
    return { status: "success", message: "Tax added. Existing completed sales are unchanged." };
  } catch (error) {
    if (error instanceof Error && error.message === "TAX_NAME_OVERLAP") return { status: "error", message: "A tax with this name already applies on or after that date. End it before adding a new rate." };
    if (error instanceof Error && error.message === "TAX_SCHEDULE_LIMIT") return { status: "error", message: "Combined tax rates cannot exceed 100% on any effective date." };
    console.error("Custom tax creation failed.", error);
    return { status: "error", message: "The tax could not be added. Please try again." };
  }
}

export async function endCustomTax(_state: CustomTaxActionState, formData: FormData): Promise<CustomTaxActionState> {
  const parsed = endSchema.safeParse({ id: formData.get("id"), endsBefore: formData.get("endsBefore") });
  if (!parsed.success) return { status: "error", message: parsed.error.issues[0]?.message ?? "Check the end date." };
  const { organization, membership } = await getMutationWorkspace(formData, { feature: "pos", operation: "change" });
  if (!canManagePricing(membership.role)) return { status: "error", message: "Only an owner or manager can manage taxes." };
  try {
    await prisma.$transaction(async (transaction) => {
      await transaction.$queryRaw`SELECT "id" FROM "Organization" WHERE "id" = ${organization.id} FOR UPDATE`;
      const schedule = await getTaxSchedule(transaction, organization.id);
      const tax = schedule.custom.find(({ id }) => id === parsed.data.id);
      if (!tax) throw new Error("TAX_NOT_AVAILABLE");
      if (parsed.data.endsBefore < tax.effectiveFrom) throw new Error("TAX_END_INVALID");
      if (tax.effectiveFrom < parsed.data.endsBefore && schedule.custom.some((other) => other.id !== tax.id && other.name.toLowerCase() === tax.name.toLowerCase() && (!other.endsBefore || other.endsBefore > other.effectiveFrom) && other.effectiveFrom < parsed.data.endsBefore && (!other.endsBefore || other.endsBefore > tax.effectiveFrom))) {
        throw new Error("TAX_NAME_OVERLAP");
      }
      tax.endsBefore = parsed.data.endsBefore;
      if (!taxScheduleWithinLimit(schedule.history, schedule.custom)) throw new Error("TAX_SCHEDULE_LIMIT");
      const updated = await transaction.customTaxSetting.updateMany({
        where: { id: tax.id, organizationId: organization.id },
        data: { endsBefore: new Date(`${parsed.data.endsBefore}T00:00:00.000Z`) },
      });
      if (updated.count !== 1) throw new Error("TAX_NOT_AVAILABLE");
      await transaction.auditLog.create({ data: {
        organizationId: organization.id, actorId: membership.userId, action: "organization.custom_tax_ended",
        entityType: "CustomTaxSetting", entityId: tax.id, details: { endsBefore: parsed.data.endsBefore },
      } });
    });
    revalidatePath("/settings");
    revalidatePath("/settings/taxes");
    revalidatePath("/pos");
    return { status: "success", message: "Tax end date saved. Existing completed sales are unchanged." };
  } catch (error) {
    if (error instanceof Error && error.message === "TAX_NOT_AVAILABLE") return { status: "error", message: "That tax is no longer available." };
    if (error instanceof Error && error.message === "TAX_END_INVALID") return { status: "error", message: "The end date cannot be before the start date." };
    if (error instanceof Error && error.message === "TAX_NAME_OVERLAP") return { status: "error", message: "This end date overlaps another rate for the same tax." };
    if (error instanceof Error && error.message === "TAX_SCHEDULE_LIMIT") return { status: "error", message: "Combined tax rates cannot exceed 100% on any effective date." };
    console.error("Custom tax end failed.", error);
    return { status: "error", message: "The tax end date could not be saved. Please try again." };
  }
}
