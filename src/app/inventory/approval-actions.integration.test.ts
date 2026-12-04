import { randomUUID } from "node:crypto";
import { PrismaPg } from "@prisma/adapter-pg";
import { MembershipRole, PrismaClient } from "@prisma/client";
import { afterAll, beforeAll, beforeEach, describe, expect, it, vi } from "vitest";

const mocks = vi.hoisted(() => ({ workspace: vi.fn(), client: null as PrismaClient | null }));
vi.mock("@/lib/prisma", () => ({ get prisma() { return mocks.client; } }));
vi.mock("@/lib/workspace", () => ({ getMutationWorkspace: mocks.workspace }));
vi.mock("next/cache", () => ({ revalidatePath: vi.fn() }));

import { decideStockRequest, requestDamageWriteOff, requestStockAdjustment, requestStockCount } from "./approval-actions";

const url = process.env.WAREHOUSE_TEST_DATABASE_URL;
const previous = { status: "idle" as const, message: "" };

describe.skipIf(!url)("warehouse stock approval transactions", () => {
  let prisma: PrismaClient;
  let organizationId: string;
  let storeId: string;
  let variantId: string;
  let levelId: string;
  let ownerId: string;
  let staffId: string;
  let staffMembershipId: string;
  let actorId: string;

  async function level() {
    return prisma.inventoryLevel.findUniqueOrThrow({ where: { id: levelId } });
  }
  async function requestForm() {
    const current = await level();
    const form = new FormData();
    form.set("workspaceStoreId", storeId);
    form.set("variantId", variantId);
    form.set("idempotencyKey", randomUUID());
    form.set("reason", "Stock inspection");
    form.set("quantityDelta", "-2");
    form.set("quantity", "2");
    form.set("expectedQuantity", String(current.quantity));
    form.set("countedQuantity", "8");
    form.set("stockRevision", String(current.stockRevision));
    form.set("inventoryLevelId", current.id);
    return form;
  }
  function decisionForm(requestId: string, decision: "approve" | "reject" = "approve") {
    const form = new FormData();
    form.set("workspaceStoreId", storeId);
    form.set("requestId", requestId);
    form.set("decision", decision);
    return form;
  }

  beforeAll(async () => {
    if (!url || new URL(url).pathname !== "/warehouse_check" || new URL(url).hostname !== "127.0.0.1") {
      throw new Error("Approval integration tests require the dedicated local warehouse_check database.");
    }
    prisma = new PrismaClient({ adapter: new PrismaPg({ connectionString: url }) });
    mocks.client = prisma;
    const owner = await prisma.user.create({ data: { email: `${randomUUID()}@example.test`, passwordHash: "test" } });
    const staff = await prisma.user.create({ data: { email: `${randomUUID()}@example.test`, passwordHash: "test" } });
    ownerId = owner.id;
    staffId = staff.id;
    const organization = await prisma.organization.create({ data: { name: "Approval test", slug: randomUUID() } });
    organizationId = organization.id;
    await prisma.organizationMembership.create({ data: { organizationId, userId: ownerId, role: "OWNER" } });
    const membership = await prisma.organizationMembership.create({ data: { organizationId, userId: staffId, role: "WAREHOUSE_STAFF" } });
    staffMembershipId = membership.id;
    const store = await prisma.store.create({ data: { organizationId, name: "Warehouse", code: "WH", type: "WAREHOUSE" } });
    storeId = store.id;
    await prisma.organizationStoreAssignment.create({ data: { organizationId, membershipId: staffMembershipId, storeId } });
    const product = await prisma.product.create({ data: { organizationId, name: "Approval product" } });
    const variant = await prisma.productVariant.create({ data: { organizationId, productId: product.id, sku: "APPROVAL", unitPrice: 1, singleUnitPrice: 1 } });
    variantId = variant.id;
    const initialLevel = await prisma.inventoryLevel.create({ data: { organizationId, storeId, variantId, quantity: 10, reserved: 3 } });
    levelId = initialLevel.id;
  });

  beforeEach(async () => {
    await prisma.auditLog.deleteMany({ where: { organizationId } });
    await prisma.inventoryMovement.deleteMany({ where: { organizationId } });
    await prisma.stockApprovalRequest.deleteMany({ where: { organizationId } });
    await prisma.inventoryLevel.update({ where: { id: levelId }, data: { quantity: 10, reserved: 3 } });
    actorId = staffId;
    mocks.workspace.mockImplementation(async () => ({
      organization: { id: organizationId }, membership: { userId: actorId, role: MembershipRole.OWNER }, store: { id: storeId },
    }));
  });

  afterAll(async () => {
    if (!prisma) return;
    if (organizationId) {
      await prisma.auditLog.deleteMany({ where: { organizationId } });
      await prisma.inventoryMovement.deleteMany({ where: { organizationId } });
      await prisma.stockApprovalRequest.deleteMany({ where: { organizationId } });
      await prisma.organization.delete({ where: { id: organizationId } });
    }
    if (ownerId || staffId) await prisma.user.deleteMany({ where: { id: { in: [ownerId, staffId].filter(Boolean) } } });
    await prisma.$disconnect();
  });

  it("keeps all three request types pending without stock changes, then applies approvals and rejection once", async () => {
    const adjustment = await requestForm();
    const count = await requestForm();
    const damage = await requestForm();
    expect(await requestStockAdjustment(previous, adjustment)).toMatchObject({ status: "success" });
    expect(await requestStockAdjustment(previous, adjustment)).toMatchObject({ status: "success" });
    expect(await requestStockCount(previous, count)).toMatchObject({ status: "success" });
    expect(await requestDamageWriteOff(previous, damage)).toMatchObject({ status: "success" });
    expect((await level()).quantity).toBe(10);
    expect(await prisma.inventoryMovement.count({ where: { organizationId } })).toBe(0);
    const requests = await prisma.stockApprovalRequest.findMany({ where: { organizationId } });
    expect(requests).toHaveLength(3);
    const countRequest = requests.find((request) => request.type === "COUNT");
    const adjustmentRequest = requests.find((request) => request.type === "ADJUSTMENT");
    const damageRequest = requests.find((request) => request.type === "DAMAGE");
    if (!countRequest || !adjustmentRequest || !damageRequest) throw new Error("Missing requests");
    actorId = ownerId;
    expect(await decideStockRequest(previous, decisionForm(adjustmentRequest.id, "reject"))).toMatchObject({ status: "success" });
    expect((await level()).quantity).toBe(10);
    expect(await decideStockRequest(previous, decisionForm(countRequest.id))).toMatchObject({ status: "success" });
    expect((await level()).quantity).toBe(8);
    const decisions = await Promise.all([decideStockRequest(previous, decisionForm(damageRequest.id)), decideStockRequest(previous, decisionForm(damageRequest.id))]);
    expect(decisions.map(({ status }) => status).sort()).toEqual(["error", "success"]);
    expect((await level()).quantity).toBe(6);
    expect(await prisma.inventoryMovement.count({ where: { organizationId } })).toBe(2);
  });

  it("rejects a count after stock changes and returns to the original quantity", async () => {
    expect(await requestStockCount(previous, await requestForm())).toMatchObject({ status: "success" });
    const request = await prisma.stockApprovalRequest.findFirstOrThrow({ where: { organizationId } });
    await prisma.inventoryLevel.update({ where: { id: levelId }, data: { quantity: 9 } });
    await prisma.inventoryLevel.update({ where: { id: levelId }, data: { quantity: 10 } });
    actorId = ownerId;
    expect(await decideStockRequest(previous, decisionForm(request.id))).toMatchObject({ status: "error", message: expect.stringContaining("fresh count") });
    expect((await level()).quantity).toBe(10);
    expect(await decideStockRequest(previous, decisionForm(request.id, "reject"))).toMatchObject({ status: "success" });
  });

  it("rechecks current staff assignment and reviewer role inside the transaction", async () => {
    const form = await requestForm();
    await prisma.organizationStoreAssignment.deleteMany({ where: { organizationId, membershipId: staffMembershipId } });
    try {
      expect(await requestStockAdjustment(previous, form)).toMatchObject({ status: "error", message: expect.stringContaining("permission") });
    } finally {
      await prisma.organizationStoreAssignment.create({ data: { organizationId, membershipId: staffMembershipId, storeId } });
    }
    expect(await requestStockAdjustment(previous, form)).toMatchObject({ status: "success" });
    const request = await prisma.stockApprovalRequest.findFirstOrThrow({ where: { organizationId } });
    expect(await decideStockRequest(previous, decisionForm(request.id))).toMatchObject({ status: "error", message: expect.stringContaining("permission") });
    expect((await level()).quantity).toBe(10);
  });

  it("rejects stale forms and idempotency keys reused for different details", async () => {
    const staleCount = await requestForm();
    await prisma.inventoryLevel.update({ where: { id: levelId }, data: { quantity: 11 } });
    expect(await requestStockCount(previous, staleCount)).toMatchObject({ status: "error", message: expect.stringContaining("fresh count") });
    expect(await prisma.stockApprovalRequest.count({ where: { organizationId } })).toBe(0);
    const adjustment = await requestForm();
    expect(await requestStockAdjustment(previous, adjustment)).toMatchObject({ status: "success" });
    adjustment.set("quantityDelta", "2");
    expect(await requestStockAdjustment(previous, adjustment)).toMatchObject({ status: "error", message: expect.stringContaining("different details") });
    expect(await prisma.stockApprovalRequest.count({ where: { organizationId } })).toBe(1);
    expect((await level()).quantity).toBe(11);
  });

  it("rechecks reserved stock at approval", async () => {
    expect(await requestDamageWriteOff(previous, await requestForm())).toMatchObject({ status: "success" });
    const request = await prisma.stockApprovalRequest.findFirstOrThrow({ where: { organizationId } });
    await prisma.inventoryLevel.update({ where: { id: levelId }, data: { reserved: 9 } });
    actorId = ownerId;
    expect(await decideStockRequest(previous, decisionForm(request.id))).toMatchObject({ status: "error", message: expect.stringContaining("available stock") });
    expect((await level()).quantity).toBe(10);
  });

  it("allows inventory managers to request damage but not authorize it", async () => {
    await prisma.organizationMembership.update({ where: { id: staffMembershipId }, data: { role: "INVENTORY_MANAGER" } });
    try {
      expect(await requestDamageWriteOff(previous, await requestForm())).toMatchObject({ status: "success" });
      const request = await prisma.stockApprovalRequest.findFirstOrThrow({ where: { organizationId } });
      const ownerMember = await prisma.organizationMembership.findUniqueOrThrow({ where: { organizationId_userId: { organizationId, userId: ownerId } } });
      await prisma.organizationMembership.update({ where: { id: ownerMember.id }, data: { role: "INVENTORY_MANAGER" } });
      await prisma.organizationStoreAssignment.upsert({
        where: { membershipId_storeId: { membershipId: ownerMember.id, storeId } },
        create: { organizationId, membershipId: ownerMember.id, storeId }, update: {},
      });
      actorId = ownerId;
      expect(await decideStockRequest(previous, decisionForm(request.id))).toMatchObject({ status: "error" });
      expect((await level()).quantity).toBe(10);
      await prisma.organizationMembership.update({ where: { id: ownerMember.id }, data: { role: "OWNER" } });
      expect(await decideStockRequest(previous, decisionForm(request.id))).toMatchObject({ status: "success" });
      expect((await level()).quantity).toBe(8);
    } finally {
      await prisma.organizationMembership.update({ where: { id: staffMembershipId }, data: { role: "WAREHOUSE_STAFF" } });
      await prisma.organizationMembership.update({ where: { organizationId_userId: { organizationId, userId: ownerId } }, data: { role: "OWNER" } });
      await prisma.organizationStoreAssignment.deleteMany({ where: { organizationId, membership: { userId: ownerId }, storeId } });
    }
  });

  it("allows an assigned inventory manager to approve an adjustment exactly once", async () => {
    expect(await requestStockAdjustment(previous, await requestForm())).toMatchObject({ status: "success" });
    const request = await prisma.stockApprovalRequest.findFirstOrThrow({ where: { organizationId } });
    await prisma.organizationMembership.update({ where: { organizationId_userId: { organizationId, userId: ownerId } }, data: { role: "INVENTORY_MANAGER" } });
    await prisma.organizationStoreAssignment.create({ data: {
      organizationId, storeId,
      membershipId: (await prisma.organizationMembership.findUniqueOrThrow({ where: { organizationId_userId: { organizationId, userId: ownerId } } })).id,
    } });
    try {
      actorId = ownerId;
      expect(await decideStockRequest(previous, decisionForm(request.id))).toMatchObject({ status: "success" });
      expect(await decideStockRequest(previous, decisionForm(request.id))).toMatchObject({ status: "error" });
      expect((await level()).quantity).toBe(8);
      expect(await prisma.inventoryMovement.count({ where: { organizationId } })).toBe(1);
    } finally {
      await prisma.organizationMembership.update({ where: { organizationId_userId: { organizationId, userId: ownerId } }, data: { role: "OWNER" } });
    }
  });
});
