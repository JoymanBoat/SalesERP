"use server";

import { Prisma } from "@prisma/client";
import { revalidatePath } from "next/cache";
import { z } from "zod";

import { canManageSupplierInvoices } from "@/lib/permissions";
import { prisma } from "@/lib/prisma";
import { getMutationWorkspace } from "@/lib/workspace";

export type ExpenseCategoryState = { status: "idle" | "error" | "success"; message: string };

export async function saveExpenseCategory(_state: ExpenseCategoryState, formData: FormData): Promise<ExpenseCategoryState> {
  const parsed = z.object({
    name: z.string().trim().min(2, "Enter a category name of at least two characters.").max(80),
    id: z.string().min(1).max(40).optional(),
  }).safeParse({ name: formData.get("name"), id: formData.get("id") || undefined });
  if (!parsed.success) return { status: "error", message: parsed.error.issues[0]?.message ?? "Check the category." };
  const { organization, membership } = await getMutationWorkspace(formData, { operation: "change" });
  if (!canManageSupplierInvoices(membership.role)) return { status: "error", message: "Your role cannot manage expense categories." };
  try {
    await prisma.$transaction(async (tx) => {
      await tx.$queryRaw`SELECT "id" FROM "Organization" WHERE "id" = ${organization.id} FOR UPDATE`;
      const current = await tx.organizationMembership.findFirst({ where: { organizationId: organization.id, userId: membership.userId }, select: { role: true } });
      if (!current || !canManageSupplierInvoices(current.role)) throw new Error("ACCESS");
      let id = parsed.data.id;
      if (id) {
        const category = await tx.expenseCategory.findFirst({ where: { id, organizationId: organization.id } });
        if (!category) throw new Error("NOT_FOUND");
        await tx.expenseCategory.update({ where: { id }, data: { name: parsed.data.name } });
        await tx.expense.updateMany({ where: { organizationId: organization.id, category: category.name }, data: { category: parsed.data.name, revision: { increment: 1 } } });
      } else {
        const category = await tx.expenseCategory.create({ data: { organizationId: organization.id, name: parsed.data.name } });
        id = category.id;
      }
      await tx.auditLog.create({ data: { organizationId: organization.id, actorId: membership.userId, action: parsed.data.id ? "expense_category.updated" : "expense_category.created", entityType: "ExpenseCategory", entityId: id, details: { name: parsed.data.name } } });
    });
    revalidatePath("/settings/expense-categories");
    revalidatePath("/expenses");
    return { status: "success", message: parsed.data.id ? "Category updated." : "Category added." };
  } catch (error) {
    if (error instanceof Error && error.message === "ACCESS") return { status: "error", message: "Your access has changed." };
    if (error instanceof Error && error.message === "NOT_FOUND") return { status: "error", message: "That category is no longer available." };
    if (error instanceof Prisma.PrismaClientKnownRequestError && error.code === "P2002") return { status: "error", message: "A category with that name already exists." };
    console.error("Expense category save failed.", error);
    return { status: "error", message: "The category could not be saved. Please try again." };
  }
}
