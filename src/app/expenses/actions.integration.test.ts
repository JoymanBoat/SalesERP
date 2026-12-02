import { randomUUID } from "node:crypto";
import { PrismaPg } from "@prisma/adapter-pg";
import { PrismaClient } from "@prisma/client";
import { afterAll, beforeAll, beforeEach, describe, expect, it, vi } from "vitest";

const mocks = vi.hoisted(() => ({ workspace: vi.fn(), client: null as PrismaClient | null }));
vi.mock("@/lib/prisma", () => ({ get prisma() { return mocks.client; } }));
vi.mock("@/lib/workspace", () => ({ getMutationWorkspace: mocks.workspace }));
vi.mock("next/cache", () => ({ revalidatePath: vi.fn() }));

import { saveExpense, voidExpense } from "./actions";
import { saveExpenseCategory } from "@/app/settings/expense-categories/actions";

const url = process.env.WAREHOUSE_TEST_DATABASE_URL;
const previous = { status: "idle" as const, message: "" };

describe.skipIf(!url)("expense transactions on isolated PostgreSQL", () => {
  let prisma: PrismaClient;
  let organizationId: string;
  let storeId: string;
  let userId: string;
  let membershipId: string;
  function form(key = randomUUID()) {
    const data = new FormData();
    data.set("workspaceStoreId", storeId);
    data.set("requestKey", key);
    data.set("date", "2026-11-21");
    data.set("description", "Delivery fuel");
    data.set("category", "Transport");
    data.set("amount", "25.50");
    data.set("note", "Local delivery");
    return data;
  }
  beforeAll(async () => {
    if (!url || new URL(url).pathname !== "/warehouse_check" || new URL(url).hostname !== "127.0.0.1") throw new Error("Requires the dedicated local warehouse_check database.");
    prisma = new PrismaClient({ adapter: new PrismaPg({ connectionString: url }) });
    mocks.client = prisma;
    const user = await prisma.user.create({ data: { email: `${randomUUID()}@example.test`, passwordHash: "test" } });
    userId = user.id;
    const organization = await prisma.organization.create({ data: { name: "Expense test", slug: randomUUID() } });
    organizationId = organization.id;
    await prisma.expenseCategory.create({ data: { organizationId, name: "Transport" } });
    const store = await prisma.store.create({ data: { organizationId, name: "Test", code: "TEST" } });
    storeId = store.id;
    const member = await prisma.organizationMembership.create({ data: { organizationId, userId, role: "ACCOUNTANT" } });
    membershipId = member.id;
    await prisma.organizationStoreAssignment.create({ data: { organizationId, storeId, membershipId } });
    mocks.workspace.mockImplementation(async () => ({ organization: { id: organizationId }, store: { id: storeId }, membership: { userId, role: "ACCOUNTANT" } }));
  });
  beforeEach(async () => {
    await prisma.auditLog.deleteMany({ where: { organizationId } });
    await prisma.expense.deleteMany({ where: { organizationId } });
  });
  afterAll(async () => {
    if (!prisma) return;
    await prisma.auditLog.deleteMany({ where: { organizationId } });
    await prisma.expense.deleteMany({ where: { organizationId } });
    await prisma.expenseCategory.deleteMany({ where: { organizationId } });
    await prisma.organization.delete({ where: { id: organizationId } });
    await prisma.user.delete({ where: { id: userId } });
    await prisma.$disconnect();
  });

  it("records a receipt once, audits edits, and voids without losing history", async () => {
    const data = form();
    data.set("receipt", new File(["%PDF-1.4 example"], "receipt.pdf", { type: "application/pdf" }));
    expect(await saveExpense(previous, data)).toMatchObject({ status: "success" });
    expect(await saveExpense(previous, data)).toMatchObject({ status: "success" });
    const expense = await prisma.expense.findFirstOrThrow({ where: { organizationId } });
    expect(expense.receiptType).toBe("application/pdf");
    expect(await prisma.expense.count({ where: { organizationId } })).toBe(1);
    const edit = form();
    edit.set("expenseId", expense.id);
    edit.set("revision", "0");
    edit.set("amount", "30.00");
    expect(await saveExpense(previous, edit)).toMatchObject({ status: "success" });
    expect(await saveExpense(previous, edit)).toMatchObject({ status: "error", message: expect.stringContaining("changed") });
    const voidForm = new FormData();
    voidForm.set("expenseId", expense.id);
    voidForm.set("revision", "1");
    voidForm.set("reason", "Duplicate entry");
    voidForm.set("workspaceStoreId", storeId);
    expect(await voidExpense(previous, voidForm)).toMatchObject({ status: "success" });
    expect((await prisma.expense.aggregate({ where: { organizationId, voidedAt: null }, _sum: { amount: true } }))._sum.amount).toBeNull();
    expect(await prisma.auditLog.count({ where: { organizationId, entityId: expense.id } })).toBe(3);
    expect((await prisma.expense.findUniqueOrThrow({ where: { id: expense.id } })).receiptType).toBe("application/pdf");
  });

  it("rejects malformed receipts, invalid amounts, stale locations, and revoked permissions", async () => {
    const invalid = form();
    invalid.set("receipt", new File(["bad data"], "receipt.pdf", { type: "application/pdf" }));
    expect(await saveExpense(previous, invalid)).toMatchObject({ status: "error", message: expect.stringContaining("PNG") });
    const amount = form();
    amount.set("amount", "1.999");
    expect(await saveExpense(previous, amount)).toMatchObject({ status: "error" });
    const category = form();
    category.set("category", "Not configured");
    expect(await saveExpense(previous, category)).toMatchObject({ status: "error", message: expect.stringContaining("category") });
    const stale = form();
    stale.set("workspaceStoreId", "other");
    expect(await saveExpense(previous, stale)).toMatchObject({ status: "error", message: expect.stringContaining("location changed") });
    await prisma.organizationStoreAssignment.deleteMany({ where: { membershipId } });
    try {
      expect(await saveExpense(previous, form())).toMatchObject({ status: "error", message: expect.stringContaining("permission") });
    } finally {
      await prisma.organizationStoreAssignment.create({ data: { organizationId, storeId, membershipId } });
    }
    expect(await prisma.expense.count({ where: { organizationId } })).toBe(0);
  });

  it("renames configured categories on existing expenses and rejects duplicates", async () => {
    expect(await saveExpense(previous, form())).toMatchObject({ status: "success" });
    const category = await prisma.expenseCategory.findFirstOrThrow({ where: { organizationId, name: "Transport" } });
    const rename = new FormData();
    rename.set("id", category.id);
    rename.set("name", "Travel");
    try {
      expect(await saveExpenseCategory(previous, rename)).toMatchObject({ status: "success" });
      expect(await prisma.expense.findFirstOrThrow({ where: { organizationId } })).toMatchObject({ category: "Travel", revision: 1 });
      const duplicate = new FormData();
      duplicate.set("name", "Travel");
      expect(await saveExpenseCategory(previous, duplicate)).toMatchObject({ status: "error", message: expect.stringContaining("already exists") });
      const invalid = form();
      expect(await saveExpense(previous, invalid)).toMatchObject({ status: "error" });
    } finally {
      await prisma.expenseCategory.update({ where: { id: category.id }, data: { name: "Transport" } });
    }
  });
});
