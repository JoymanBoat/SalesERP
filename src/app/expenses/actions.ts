"use server";

import { createHash } from "node:crypto";
import { Prisma } from "@prisma/client";
import { revalidatePath } from "next/cache";
import { z } from "zod";

import { isCalendarDate } from "@/lib/calendar-date";
import { getCurrentLocationAccess } from "@/lib/location-access";
import { canManageSupplierInvoices } from "@/lib/permissions";
import { prisma } from "@/lib/prisma";
import { getMutationWorkspace } from "@/lib/workspace";

export type ExpenseState = { status: "idle" | "error" | "success"; message: string };

const expenseSchema = z.object({
  date: z.string().refine(isCalendarDate, "Enter a valid expense date."),
  description: z.string().trim().min(2, "Enter a description.").max(160),
  category: z.string().trim().min(2, "Enter a category.").max(80),
  amount: z.string().regex(/^(?:0|[1-9]\d{0,9})(?:\.\d{1,2})?$/, "Enter an amount with at most two decimal places.").refine((value) => new Prisma.Decimal(value).gt(0), "Amount must be greater than zero."),
  note: z.string().trim().max(500),
});

function failure(error: unknown): ExpenseState {
  if (error instanceof Error) {
    const messages: Record<string, string> = {
      ACCESS: "You no longer have permission for this location.",
      STALE: "This expense changed or was voided. Refresh before trying again.",
      KEY: "This request was already used for different expense details. Refresh and try again.",
      CATEGORY: "That expense category is no longer available. Refresh and select a category.",
    };
    if (messages[error.message]) return { status: "error", message: messages[error.message] };
  }
  console.error("Expense operation failed.", error);
  return { status: "error", message: "The expense could not be saved. Please try again." };
}

async function receiptFromForm(formData: FormData) {
  const file = formData.get("receipt");
  if (file === null || (file instanceof File && file.size === 0)) return null;
  if (!(file instanceof File) || file.size > 4_000_000) throw new Error("RECEIPT_SIZE");
  const bytes = new Uint8Array(await file.arrayBuffer());
  const png = [137, 80, 78, 71, 13, 10, 26, 10].every((value, i) => bytes[i] === value);
  const jpeg = bytes.length >= 3 && bytes[0] === 255 && bytes[1] === 216 && bytes[2] === 255;
  const pdf = [37, 80, 68, 70, 45].every((value, i) => bytes[i] === value);
  if (!png && !jpeg && !pdf) throw new Error("RECEIPT_TYPE");
  return { bytes, type: png ? "image/png" : jpeg ? "image/jpeg" : "application/pdf" };
}

export async function saveExpense(_state: ExpenseState, formData: FormData): Promise<ExpenseState> {
  const parsed = expenseSchema.safeParse({
    date: formData.get("date"), description: formData.get("description"), category: formData.get("category"),
    amount: formData.get("amount"), note: formData.get("note"),
  });
  if (!parsed.success) return { status: "error", message: parsed.error.issues[0]?.message ?? "Check the expense details." };
  const expenseId = formData.get("expenseId");
  const edit = expenseId !== null;
  const id = edit ? z.string().cuid().safeParse(expenseId) : null;
  const revision = edit ? z.coerce.number().int().min(0).safeParse(formData.get("revision")) : null;
  const key = !edit ? z.string().uuid().safeParse(formData.get("requestKey")) : null;
  if ((edit && (!id?.success || !revision?.success)) || (!edit && !key?.success)) return { status: "error", message: "This form is out of date. Refresh and try again." };
  let receipt: Awaited<ReturnType<typeof receiptFromForm>>;
  try {
    receipt = await receiptFromForm(formData);
  } catch (error) {
    if (error instanceof Error && error.message === "RECEIPT_SIZE") return { status: "error", message: "Choose a receipt no larger than 4 MB." };
    if (error instanceof Error && error.message === "RECEIPT_TYPE") return { status: "error", message: "Receipts must be PNG, JPEG, or PDF files." };
    console.error("Expense receipt read failed.", error);
    return { status: "error", message: "The receipt could not be read. Please try again." };
  }
  const removeReceipt = formData.get("removeReceipt") === "on";
  if (receipt && removeReceipt) return { status: "error", message: "Choose a new receipt or remove the existing one, not both." };
  const { organization, membership, store } = await getMutationWorkspace(formData, { operation: "change" });
  if (!canManageSupplierInvoices(membership.role)) return { status: "error", message: "Your role cannot manage expenses." };
  if (formData.get("workspaceStoreId") !== store.id) return { status: "error", message: "Your active location changed. Refresh and try again." };
  const input = parsed.data;
  const payloadHash = createHash("sha256").update(JSON.stringify({ ...input, storeId: store.id, receipt: receipt ? createHash("sha256").update(receipt.bytes).digest("hex") : null })).digest("hex");
  try {
    await prisma.$transaction(async (tx) => {
      await tx.$queryRaw`SELECT "id" FROM "Organization" WHERE "id" = ${organization.id} FOR UPDATE`;
      const access = await getCurrentLocationAccess(tx, organization.id, membership.userId, store.id);
      if (!access || !canManageSupplierInvoices(access.member.role)) throw new Error("ACCESS");
      const category = await tx.expenseCategory.findUnique({ where: { organizationId_name: { organizationId: organization.id, name: input.category } }, select: { id: true } });
      if (!category) throw new Error("CATEGORY");
      const fields = { date: new Date(`${input.date}T00:00:00.000Z`), description: input.description, category: input.category, amount: new Prisma.Decimal(input.amount), note: input.note || null };
      if (!edit && key?.success) {
        const existing = await tx.expense.findUnique({ where: { organizationId_requestKey: { organizationId: organization.id, requestKey: key.data } } });
        if (existing) {
          if (existing.createdById !== membership.userId || existing.payloadHash !== payloadHash) throw new Error("KEY");
          return;
        }
        const created = await tx.expense.create({ data: {
          ...fields, organizationId: organization.id, storeId: store.id, createdById: membership.userId,
          requestKey: key.data, payloadHash, ...(receipt ? { receipt: receipt.bytes, receiptType: receipt.type } : {}),
        } });
        await tx.auditLog.create({ data: { organizationId: organization.id, actorId: membership.userId, action: "expense.created", entityType: "Expense", entityId: created.id, details: { storeId: store.id, ...input, receiptAttached: Boolean(receipt) } } });
      } else if (id?.success && revision?.success) {
        const previous = await tx.expense.findFirst({ where: { id: id.data, organizationId: organization.id, storeId: store.id, voidedAt: null, revision: revision.data }, select: { date: true, description: true, category: true, amount: true, note: true, receiptType: true } });
        if (!previous) throw new Error("STALE");
        const updated = await tx.expense.updateMany({ where: { id: id.data, organizationId: organization.id, storeId: store.id, voidedAt: null, revision: revision.data }, data: {
          ...fields, revision: { increment: 1 }, ...(receipt ? { receipt: receipt.bytes, receiptType: receipt.type } : removeReceipt ? { receipt: null, receiptType: null } : {}),
        } });
        if (updated.count !== 1) throw new Error("STALE");
        await tx.auditLog.create({ data: { organizationId: organization.id, actorId: membership.userId, action: "expense.updated", entityType: "Expense", entityId: id.data, details: {
          storeId: store.id, previous: { ...previous, date: previous.date.toISOString().slice(0, 10), amount: previous.amount.toString() }, updated: input, receiptChanged: Boolean(receipt) || removeReceipt,
        } } });
      }
    });
    revalidatePath("/expenses");
    return { status: "success", message: edit ? "Expense updated." : "Expense recorded." };
  } catch (error) {
    return failure(error);
  }
}

export async function voidExpense(_state: ExpenseState, formData: FormData): Promise<ExpenseState> {
  const parsed = z.object({ id: z.string().cuid(), revision: z.coerce.number().int().min(0), reason: z.string().trim().min(3).max(160) }).safeParse({
    id: formData.get("expenseId"), revision: formData.get("revision"), reason: formData.get("reason"),
  });
  if (!parsed.success) return { status: "error", message: "Enter a reason for voiding this expense." };
  const { organization, membership, store } = await getMutationWorkspace(formData, { operation: "change" });
  if (!canManageSupplierInvoices(membership.role)) return { status: "error", message: "Your role cannot manage expenses." };
  if (formData.get("workspaceStoreId") !== store.id) return { status: "error", message: "Your active location changed. Refresh and try again." };
  try {
    await prisma.$transaction(async (tx) => {
      await tx.$queryRaw`SELECT "id" FROM "Organization" WHERE "id" = ${organization.id} FOR UPDATE`;
      const access = await getCurrentLocationAccess(tx, organization.id, membership.userId, store.id);
      if (!access || !canManageSupplierInvoices(access.member.role)) throw new Error("ACCESS");
      const updated = await tx.expense.updateMany({ where: { id: parsed.data.id, organizationId: organization.id, storeId: store.id, revision: parsed.data.revision, voidedAt: null }, data: { voidedAt: new Date(), revision: { increment: 1 } } });
      if (updated.count !== 1) throw new Error("STALE");
      await tx.auditLog.create({ data: { organizationId: organization.id, actorId: membership.userId, action: "expense.voided", entityType: "Expense", entityId: parsed.data.id, details: { storeId: store.id, reason: parsed.data.reason } } });
    });
    revalidatePath("/expenses");
    return { status: "success", message: "Expense voided and excluded from totals." };
  } catch (error) {
    return failure(error);
  }
}
