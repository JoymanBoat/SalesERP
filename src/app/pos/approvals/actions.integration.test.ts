import { randomUUID } from "node:crypto";
import { PrismaPg } from "@prisma/adapter-pg";
import { MembershipRole, PrismaClient } from "@prisma/client";
import { afterAll, beforeAll, describe, expect, it, vi } from "vitest";

const mocks = vi.hoisted(() => ({ workspace: vi.fn(), client: null as PrismaClient | null }));
vi.mock("@/lib/prisma", () => ({ get prisma() { return mocks.client; } }));
vi.mock("@/lib/workspace", () => ({ getMutationWorkspace: mocks.workspace }));
vi.mock("next/cache", () => ({ revalidatePath: vi.fn() }));

import { decidePosApproval, requestPosApproval } from "./actions";

const url = process.env.WAREHOUSE_TEST_DATABASE_URL;
const previous = { status: "idle" as const, message: "" };

describe.skipIf(!url)("POS approval transactions", () => {
  let prisma: PrismaClient;
  let organizationId: string;
  let storeId: string;
  let registerId: string;
  let ownerId: string;
  let cashierId: string;
  let cashierMembershipId: string;
  let shiftId: string;
  let actor: "cashier" | "owner";
  let number = 0;

  beforeAll(async () => {
    if (!url || new URL(url).hostname !== "127.0.0.1" || new URL(url).pathname !== "/warehouse_check") throw new Error("Requires the dedicated local warehouse_check database.");
    prisma = new PrismaClient({ adapter: new PrismaPg({ connectionString: url }) });
    mocks.client = prisma;
    ownerId = (await prisma.user.create({ data: { email: `${randomUUID()}@example.test`, passwordHash: "test" } })).id;
    cashierId = (await prisma.user.create({ data: { email: `${randomUUID()}@example.test`, passwordHash: "test" } })).id;
    organizationId = (await prisma.organization.create({ data: { name: "POS approval test", slug: randomUUID() } })).id;
    storeId = (await prisma.store.create({ data: { organizationId, name: "Shop", code: "SHOP" } })).id;
    registerId = (await prisma.posRegister.create({ data: { organizationId, storeId, name: "Till", code: "TILL" } })).id;
    await prisma.organizationMembership.create({ data: { organizationId, userId: ownerId, role: "OWNER" } });
    cashierMembershipId = (await prisma.organizationMembership.create({ data: { organizationId, userId: cashierId, role: "CASHIER" } })).id;
    await prisma.organizationStoreAssignment.create({ data: { organizationId, storeId, membershipId: cashierMembershipId } });
    await prisma.posRegisterAssignment.create({ data: { organizationId, storeId, registerId, membershipId: cashierMembershipId } });
    shiftId = (await prisma.registerShift.create({ data: { organizationId, storeId, registerId, openedById: ownerId, openingCash: 0 } })).id;
    mocks.workspace.mockImplementation(async () => ({
      organization: { id: organizationId }, store: { id: storeId }, register: { id: registerId },
      membership: { userId: actor === "owner" ? ownerId : cashierId, role: actor === "owner" ? MembershipRole.OWNER : MembershipRole.CASHIER },
    }));
  });

  afterAll(async () => {
    if (!prisma) return;
    await prisma.auditLog.deleteMany({ where: { organizationId } });
    await prisma.posApprovalRequest.deleteMany({ where: { organizationId } });
    await prisma.saleReturnItem.deleteMany({ where: { saleReturn: { organizationId } } });
    await prisma.saleReturn.deleteMany({ where: { organizationId } });
    await prisma.refund.deleteMany({ where: { organizationId } });
    await prisma.payment.deleteMany({ where: { order: { organizationId } } });
    await prisma.order.deleteMany({ where: { organizationId } });
    await prisma.registerShift.deleteMany({ where: { organizationId } });
    await prisma.organization.delete({ where: { id: organizationId } });
    await prisma.user.deleteMany({ where: { id: { in: [ownerId, cashierId] } } });
    await prisma.$disconnect();
  });

  async function order(draft = false) {
    return prisma.order.create({ data: {
      organizationId, storeId, registerShiftId: shiftId, number: ++number,
      status: draft ? "DRAFT" : "PAID", subtotal: 20, total: 20,
      items: { create: { productName: "Test", sku: "TEST", quantity: 2, unitPrice: 10, lineTotal: 20 } },
      ...(draft ? {} : { payments: { create: { method: "CASH", status: "SUCCEEDED", amount: 20 } } }),
    }, include: { items: true } });
  }
  function request(type: string, orderId: string, itemId?: string) {
    const form = new FormData();
    form.set("type", type);
    form.set("orderId", orderId);
    form.set("reason", "Customer request");
    form.set("idempotencyKey", randomUUID());
    if (type === "REFUND") form.set("amount", "10.00");
    if (type === "RETURN") form.set("lines", JSON.stringify([{ itemId, quantity: 1, restock: false }]));
    return form;
  }
  function decision(id: string, value = "approve") {
    const form = new FormData();
    form.set("id", id);
    form.set("decision", value);
    return form;
  }

  it("submits idempotently and approves each operation once", async () => {
    for (const type of ["REFUND", "RETURN", "VOID"]) {
      const sale = await order(type === "VOID");
      const form = request(type, sale.id, sale.items[0].id);
      actor = "cashier";
      expect(await requestPosApproval(previous, form)).toMatchObject({ status: "success" });
      expect(await requestPosApproval(previous, form)).toMatchObject({ status: "success" });
      const approval = await prisma.posApprovalRequest.findUniqueOrThrow({ where: { organizationId_requestKey: { organizationId, requestKey: String(form.get("idempotencyKey")) } } });
      expect(approval.status).toBe("PENDING");
      expect(await prisma.refund.count({ where: { orderId: sale.id } })).toBe(0);
      actor = "owner";
      const results = await Promise.all([decidePosApproval(previous, decision(approval.id)), decidePosApproval(previous, decision(approval.id))]);
      expect(results.filter((result) => result.status === "success")).toHaveLength(1);
      expect((await prisma.posApprovalRequest.findUniqueOrThrow({ where: { id: approval.id } })).status).toBe("APPROVED");
      expect((await prisma.order.findUniqueOrThrow({ where: { id: sale.id } })).status).toBe(type === "VOID" ? "CANCELLED" : "PARTIALLY_REFUNDED");
      expect(await prisma.refund.count({ where: { orderId: sale.id } })).toBe(type === "VOID" ? 0 : 1);
    }
  });

  it("rejects unauthorized requests and rolls back an approval if the shift is closed", async () => {
    const sale = await order();
    const form = request("REFUND", sale.id);
    actor = "cashier";
    await prisma.posRegisterAssignment.deleteMany({ where: { membershipId: cashierMembershipId } });
    expect(await requestPosApproval(previous, form)).toMatchObject({ status: "error" });
    await prisma.posRegisterAssignment.create({ data: { organizationId, storeId, registerId, membershipId: cashierMembershipId } });
    expect(await requestPosApproval(previous, form)).toMatchObject({ status: "success" });
    const approval = await prisma.posApprovalRequest.findUniqueOrThrow({ where: { organizationId_requestKey: { organizationId, requestKey: String(form.get("idempotencyKey")) } } });
    expect(await decidePosApproval(previous, decision(approval.id))).toMatchObject({ status: "error" });
    actor = "owner";
    await prisma.registerShift.update({ where: { id: shiftId }, data: { closedAt: new Date(), closedById: ownerId, closingCash: 0, cashVariance: 0, expectedCash: 0, cashSales: 0, cashRefunds: 0 } });
    expect(await decidePosApproval(previous, decision(approval.id))).toMatchObject({ status: "error", message: expect.stringContaining("shift") });
    expect(await prisma.refund.count({ where: { orderId: sale.id } })).toBe(0);
    expect((await prisma.posApprovalRequest.findUniqueOrThrow({ where: { id: approval.id } })).status).toBe("PENDING");
    expect(await decidePosApproval(previous, decision(approval.id, "reject"))).toMatchObject({ status: "success" });
    expect((await prisma.posApprovalRequest.findUniqueOrThrow({ where: { id: approval.id } })).status).toBe("REJECTED");
  });
});
