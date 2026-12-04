import { randomUUID } from "node:crypto";
import { PrismaPg } from "@prisma/adapter-pg";
import { MembershipRole, PrismaClient } from "@prisma/client";
import { afterAll, beforeAll, beforeEach, describe, expect, it, vi } from "vitest";

const mocks = vi.hoisted(() => ({
  workspace: vi.fn(),
  client: null as PrismaClient | null,
}));
vi.mock("@/lib/prisma", () => ({ get prisma() { return mocks.client; } }));
vi.mock("@/lib/workspace", () => ({ getMutationWorkspace: mocks.workspace }));
vi.mock("next/cache", () => ({ revalidatePath: vi.fn() }));
vi.mock("next/headers", () => ({ cookies: vi.fn() }));
vi.mock("next/navigation", () => ({ redirect: vi.fn() }));

import { setStoreActive } from "@/app/stores/actions";
import { receivePurchaseOrder } from "@/app/purchasing/actions";
import { addOrganizationMember, updateOrganizationMemberRegisters, updateOrganizationMemberRole, updateOrganizationMemberStores } from "@/app/team/actions";
import { dispatchStockShipment, receiveStockShipment, recordStockShipmentLoss } from "./shipment-actions";

const url = process.env.WAREHOUSE_TEST_DATABASE_URL;
const previous = { status: "idle" as const, message: "" };

describe.skipIf(!url)("shipment transactions on isolated PostgreSQL", () => {
  let prisma: PrismaClient;
  let organizationId: string;
  let ownerId: string;
  let membershipId: string;
  let sourceId: string;
  let destinationId: string;
  let variantIds: string[];
  let actorId: string;
  let locationId: string;

  function workspace() {
    return { organization: { id: organizationId }, membership: { userId: actorId, role: MembershipRole.OWNER }, store: { id: locationId } };
  }

  function dispatchForm(key: string = randomUUID(), quantity = 4) {
    const form = new FormData();
    form.set("toStoreId", destinationId);
    form.set("reason", "Branch replenishment");
    form.set("idempotencyKey", key);
    form.set("workspaceStoreId", locationId);
    form.append("variantId", variantIds[0]);
    form.append("quantity", String(quantity));
    form.append("variantId", variantIds[1]);
    form.append("quantity", "2");
    return form;
  }

  function settleForm(shipmentId: string, itemId: string, quantity: number, key: string = randomUUID()) {
    const form = new FormData();
    form.set("shipmentId", shipmentId);
    form.set("itemId", itemId);
    form.set("quantity", String(quantity));
    form.set("reason", "Count confirmed");
    form.set("idempotencyKey", key);
    form.set("workspaceStoreId", locationId);
    return form;
  }

  beforeAll(async () => {
    if (!url || new URL(url).pathname !== "/warehouse_check" || new URL(url).hostname !== "127.0.0.1") {
      throw new Error("Shipment integration tests require the dedicated local warehouse_check database.");
    }
    prisma = new PrismaClient({ adapter: new PrismaPg({ connectionString: url }) });
    mocks.client = prisma;
    const user = await prisma.user.create({ data: { email: `${randomUUID()}@example.test`, passwordHash: "test" } });
    ownerId = user.id;
    const organization = await prisma.organization.create({ data: { name: "Shipment test", slug: randomUUID() } });
    organizationId = organization.id;
    const membership = await prisma.organizationMembership.create({
      data: { organizationId, userId: ownerId, role: MembershipRole.OWNER },
    });
    membershipId = membership.id;
    const source = await prisma.store.create({ data: { organizationId, name: "Source", code: "SOURCE" } });
    const destination = await prisma.store.create({ data: { organizationId, name: "Destination", code: "DEST" } });
    sourceId = source.id;
    destinationId = destination.id;
    const product = await prisma.product.create({ data: { organizationId, name: "Test product" } });
    const variants = await Promise.all(["ONE", "TWO"].map((sku) => prisma.productVariant.create({
      data: { organizationId, productId: product.id, sku, unitPrice: 1, singleUnitPrice: 1 },
    })));
    variantIds = variants.map(({ id }) => id);
    await prisma.inventoryLevel.createMany({
      data: variantIds.flatMap((variantId) => [
        { organizationId, storeId: sourceId, variantId, quantity: 10, reserved: 3 },
        { organizationId, storeId: destinationId, variantId, quantity: 1 },
      ]),
    });
  });

  beforeEach(async () => {
    await prisma.auditLog.deleteMany({ where: { organizationId } });
    await prisma.inventoryMovement.deleteMany({ where: { organizationId } });
    await prisma.stockShipmentRequest.deleteMany({ where: { organizationId } });
    await prisma.stockShipmentItem.deleteMany({ where: { organizationId } });
    await prisma.stockShipment.deleteMany({ where: { organizationId } });
    await prisma.inventoryLevel.updateMany({ where: { organizationId, storeId: sourceId }, data: { quantity: 10, reserved: 3 } });
    await prisma.inventoryLevel.updateMany({ where: { organizationId, storeId: destinationId }, data: { quantity: 1, reserved: 0 } });
    actorId = ownerId;
    locationId = sourceId;
    mocks.workspace.mockImplementation(workspace);
  });

  afterAll(async () => {
    if (!prisma) return;
    if (organizationId) {
      await prisma.auditLog.deleteMany({ where: { organizationId } });
      await prisma.inventoryMovement.deleteMany({ where: { organizationId } });
      await prisma.stockShipmentRequest.deleteMany({ where: { organizationId } });
      await prisma.stockShipmentItem.deleteMany({ where: { organizationId } });
      await prisma.stockShipment.deleteMany({ where: { organizationId } });
      await prisma.organization.delete({ where: { id: organizationId } });
    }
    if (ownerId) await prisma.user.delete({ where: { id: ownerId } });
    await prisma.$disconnect();
  });

  it("dispatches several products, receives partially, records losses, and rejects duplicate or excess operations", async () => {
    const dispatch = dispatchForm();
    expect(await dispatchStockShipment(previous, dispatch)).toMatchObject({ status: "success" });
    expect(await dispatchStockShipment(previous, dispatch)).toMatchObject({ status: "success" });
    const shipment = await prisma.stockShipment.findFirstOrThrow({ where: { organizationId }, include: { items: true } });
    expect(shipment.items).toHaveLength(2);
    const item = shipment.items.find((line) => line.variantId === variantIds[0]);
    if (!item) throw new Error("Missing shipment item");
    expect(await prisma.inventoryLevel.findUniqueOrThrow({ where: { storeId_variantId: { storeId: sourceId, variantId: variantIds[0] } } })).toMatchObject({ quantity: 6, reserved: 3 });
    expect(await prisma.inventoryLevel.findUniqueOrThrow({ where: { storeId_variantId: { storeId: destinationId, variantId: variantIds[0] } } })).toMatchObject({ quantity: 1 });
    const deactivate = new FormData();
    deactivate.set("storeId", sourceId);
    deactivate.set("active", "false");
    expect(await setStoreActive(previous, deactivate)).toMatchObject({ status: "error", message: expect.stringContaining("in-transit") });
    locationId = destinationId;
    const receipt = settleForm(shipment.id, item.id, 2);
    const results = await Promise.all([receiveStockShipment(previous, receipt), receiveStockShipment(previous, receipt)]);
    expect(results.map(({ status }) => status)).toEqual(["success", "success"]);
    expect(await prisma.inventoryLevel.findUniqueOrThrow({ where: { storeId_variantId: { storeId: destinationId, variantId: variantIds[0] } } })).toMatchObject({ quantity: 3 });
    const mismatch = settleForm(shipment.id, item.id, 1, String(receipt.get("idempotencyKey")));
    expect(await receiveStockShipment(previous, mismatch)).toMatchObject({ status: "error", message: expect.stringContaining("different transfer details") });
    expect(await receiveStockShipment(previous, settleForm(shipment.id, item.id, 3))).toMatchObject({ status: "error", message: expect.stringContaining("exceeds") });
    expect(await recordStockShipmentLoss(previous, settleForm(shipment.id, item.id, 1))).toMatchObject({ status: "success" });
    expect(await prisma.stockShipmentItem.findUniqueOrThrow({ where: { id: item.id } })).toMatchObject({ receivedQuantity: 2, lostQuantity: 1 });
    expect(await prisma.inventoryLevel.findUniqueOrThrow({ where: { storeId_variantId: { storeId: destinationId, variantId: variantIds[0] } } })).toMatchObject({ quantity: 3 });
  });

  it("serializes competing dispatches and rolls back every line when stock is insufficient", async () => {
    const results = await Promise.all([
      dispatchStockShipment(previous, dispatchForm(randomUUID(), 4)),
      dispatchStockShipment(previous, dispatchForm(randomUUID(), 4)),
    ]);
    expect(results.map(({ status }) => status).sort()).toEqual(["error", "success"]);
    expect(await prisma.inventoryLevel.findUniqueOrThrow({ where: { storeId_variantId: { storeId: sourceId, variantId: variantIds[0] } } })).toMatchObject({ quantity: 6, reserved: 3 });
    expect(await prisma.inventoryLevel.findUniqueOrThrow({ where: { storeId_variantId: { storeId: sourceId, variantId: variantIds[1] } } })).toMatchObject({ quantity: 8, reserved: 3 });
    expect(await prisma.stockShipment.count({ where: { organizationId } })).toBe(1);
  });

  it("checks current database membership and assignment rather than trusting the workspace snapshot", async () => {
    await prisma.organizationMembership.update({ where: { id: membershipId }, data: { role: MembershipRole.CASHIER } });
    expect(await dispatchStockShipment(previous, dispatchForm())).toMatchObject({ status: "error", message: expect.stringContaining("permission") });
    await prisma.organizationMembership.update({ where: { id: membershipId }, data: { role: MembershipRole.OWNER } });
  });

  it("limits warehouse staff to their assigned warehouse and prevents them from recording losses", async () => {
    expect(await dispatchStockShipment(previous, dispatchForm())).toMatchObject({ status: "success" });
    const shipment = await prisma.stockShipment.findFirstOrThrow({ where: { organizationId }, include: { items: true } });
    const item = shipment.items[0];
    await prisma.store.update({ where: { id: destinationId }, data: { type: "WAREHOUSE" } });
    await prisma.organizationMembership.update({ where: { id: membershipId }, data: { role: MembershipRole.WAREHOUSE_STAFF } });
    await prisma.organizationStoreAssignment.create({ data: { organizationId, membershipId, storeId: destinationId } });
    try {
      expect(await dispatchStockShipment(previous, dispatchForm())).toMatchObject({ status: "error", message: expect.stringContaining("permission") });
      locationId = destinationId;
      expect(await recordStockShipmentLoss(previous, settleForm(shipment.id, item.id, 1))).toMatchObject({ status: "error", message: expect.stringContaining("manager") });
      const competing = await Promise.all([
        receiveStockShipment(previous, settleForm(shipment.id, item.id, item.quantity)),
        receiveStockShipment(previous, settleForm(shipment.id, item.id, item.quantity)),
      ]);
      expect(competing.map(({ status }) => status).sort()).toEqual(["error", "success"]);
      expect(await prisma.stockShipmentItem.findUniqueOrThrow({ where: { id: item.id } })).toMatchObject({ receivedQuantity: item.quantity });
    } finally {
      await prisma.organizationStoreAssignment.deleteMany({ where: { organizationId, membershipId } });
      await prisma.organizationMembership.update({ where: { id: membershipId }, data: { role: MembershipRole.OWNER } });
      await prisma.store.update({ where: { id: destinationId }, data: { type: "SHOP" } });
    }
  });

  it("rejects a form submitted after the active location changed", async () => {
    const stale = dispatchForm();
    locationId = destinationId;
    expect(await dispatchStockShipment(previous, stale)).toMatchObject({ status: "error", message: expect.stringContaining("active location changed") });
    expect(await prisma.stockShipment.count({ where: { organizationId } })).toBe(0);
  });

  it("rechecks warehouse access when receiving supplier stock and serializes competing receipts", async () => {
    const supplier = await prisma.supplier.create({ data: { organizationId, businessName: "Test supplier" } });
    const order = await prisma.purchaseOrder.create({
      data: {
        organizationId, storeId: destinationId, supplierId: supplier.id, number: 1, subtotal: 5,
        items: { create: { variantId: variantIds[0], productName: "Test product", sku: "ONE", orderedQuantity: 5, unitCost: 1, lineTotal: 5 } },
      },
      include: { items: true },
    });
    const form = (quantity: number) => {
      const data = new FormData();
      data.set("purchaseOrderId", order.id);
      data.set("workspaceStoreId", destinationId);
      data.set("lines", JSON.stringify([{ itemId: order.items[0].id, quantity }]));
      return data;
    };
    await prisma.store.update({ where: { id: destinationId }, data: { type: "WAREHOUSE" } });
    await prisma.organizationMembership.update({ where: { id: membershipId }, data: { role: MembershipRole.WAREHOUSE_STAFF } });
    locationId = destinationId;
    mocks.workspace.mockImplementation(() => ({
      ...workspace(), membership: { userId: actorId, role: MembershipRole.WAREHOUSE_STAFF },
    }));
    try {
      expect(await receivePurchaseOrder(previous, form(2))).toMatchObject({ status: "error", message: expect.stringContaining("permission") });
      await prisma.organizationStoreAssignment.create({ data: { organizationId, membershipId, storeId: destinationId } });
      const stale = form(2);
      stale.set("workspaceStoreId", sourceId);
      expect(await receivePurchaseOrder(previous, stale)).toMatchObject({ status: "error", message: expect.stringContaining("active location changed") });
      expect(await receivePurchaseOrder(previous, form(2))).toMatchObject({ status: "success" });

      await prisma.organizationMembership.update({ where: { id: membershipId }, data: { role: MembershipRole.CASHIER } });
      expect(await receivePurchaseOrder(previous, form(1))).toMatchObject({ status: "error", message: expect.stringContaining("permission") });
      await prisma.organizationMembership.update({ where: { id: membershipId }, data: { role: MembershipRole.WAREHOUSE_STAFF } });
      await prisma.store.update({ where: { id: destinationId }, data: { active: false } });
      expect(await receivePurchaseOrder(previous, form(1))).toMatchObject({ status: "error", message: expect.stringContaining("permission") });
      await prisma.store.update({ where: { id: destinationId }, data: { active: true, type: "SHOP" } });
      expect(await receivePurchaseOrder(previous, form(1))).toMatchObject({ status: "error", message: expect.stringContaining("permission") });
      await prisma.store.update({ where: { id: destinationId }, data: { type: "WAREHOUSE" } });

      const competing = await Promise.all([receivePurchaseOrder(previous, form(2)), receivePurchaseOrder(previous, form(2))]);
      expect(competing.map(({ status }) => status).sort()).toEqual(["error", "success"]);
      expect(await prisma.purchaseOrderItem.findUniqueOrThrow({ where: { id: order.items[0].id } })).toMatchObject({ receivedQuantity: 4 });
      expect(await prisma.inventoryLevel.findUniqueOrThrow({ where: { storeId_variantId: { storeId: destinationId, variantId: variantIds[0] } } })).toMatchObject({ quantity: 5 });
    } finally {
      await prisma.organizationStoreAssignment.deleteMany({ where: { organizationId, membershipId } });
      await prisma.organizationMembership.update({ where: { id: membershipId }, data: { role: MembershipRole.OWNER } });
      await prisma.store.update({ where: { id: destinationId }, data: { active: true, type: "SHOP" } });
      await prisma.purchaseOrder.delete({ where: { id: order.id } });
      await prisma.supplier.delete({ where: { id: supplier.id } });
    }
  });

  it("restricts warehouse staff assignments and preserves active warehouse access during competing changes", async () => {
    const user = await prisma.user.create({ data: { email: `${randomUUID()}@example.test`, passwordHash: "test" } });
    const member = await prisma.organizationMembership.create({
      data: { organizationId, userId: user.id, role: MembershipRole.WAREHOUSE_STAFF },
    });
    const alternate = await prisma.store.create({ data: { organizationId, name: "Other warehouse", code: "OTHER", type: "WAREHOUSE" } });
    const register = await prisma.posRegister.create({ data: { organizationId, storeId: destinationId, name: "Register", code: "MAIN" } });
    await prisma.store.update({ where: { id: destinationId }, data: { type: "WAREHOUSE" } });
    await prisma.organizationStoreAssignment.createMany({
      data: [sourceId, destinationId].map((storeId) => ({ organizationId, membershipId: member.id, storeId })),
    });
    const assignments = (...storeIds: string[]) => {
      const data = new FormData();
      data.set("membershipId", member.id);
      for (const id of storeIds) data.append("storeIds", id);
      return data;
    };
    const deactivate = new FormData();
    deactivate.set("storeId", destinationId);
    deactivate.set("active", "false");
    const registerForm = new FormData();
    registerForm.set("membershipId", member.id);
    registerForm.set("registerIds", register.id);
    try {
      expect(await updateOrganizationMemberStores(previous, assignments(sourceId))).toMatchObject({ status: "error", message: expect.stringContaining("active warehouses") });
      expect(await updateOrganizationMemberRegisters(previous, registerForm)).toMatchObject({ status: "error", message: expect.stringContaining("cannot be assigned POS") });
      expect(await setStoreActive(previous, deactivate)).toMatchObject({ status: "error", message: expect.stringContaining("Reassign employees") });
      expect(await updateOrganizationMemberStores(previous, assignments(destinationId, alternate.id))).toMatchObject({ status: "success" });
      const results = await Promise.all([
        setStoreActive(previous, deactivate),
        updateOrganizationMemberStores(previous, assignments(destinationId)),
      ]);
      expect(results.map(({ status }) => status).sort()).toEqual(["error", "success"]);
      const activeAssignments = await prisma.organizationStoreAssignment.findMany({
        where: { membershipId: member.id, store: { active: true, type: "WAREHOUSE" } },
      });
      expect(activeAssignments.length).toBeGreaterThan(0);
    } finally {
      await prisma.organizationMembership.delete({ where: { id: member.id } });
      await prisma.user.delete({ where: { id: user.id } });
      await prisma.posRegister.delete({ where: { id: register.id } });
      await prisma.store.delete({ where: { id: alternate.id } });
      await prisma.store.update({ where: { id: destinationId }, data: { active: true, type: "SHOP" } });
    }
  });

  it("only grants the warehouse role to accounts assigned exclusively to active warehouses without registers", async () => {
    const user = await prisma.user.create({
      data: { email: `${randomUUID()}@example.test`, passwordHash: "test", emailVerified: new Date() },
    });
    await prisma.store.update({ where: { id: destinationId }, data: { type: "WAREHOUSE" } });
    const register = await prisma.posRegister.create({ data: { organizationId, storeId: destinationId, name: "Register", code: "MAIN" } });
    const add = (storeId: string) => {
      const data = new FormData();
      data.set("email", user.email);
      data.set("role", "WAREHOUSE_STAFF");
      data.set("storeIds", storeId);
      return data;
    };
    try {
      expect(await addOrganizationMember(previous, add(sourceId))).toMatchObject({ status: "error", message: expect.stringContaining("active warehouses") });
      expect(await addOrganizationMember(previous, add(destinationId))).toMatchObject({ status: "success" });
      const member = await prisma.organizationMembership.findUniqueOrThrow({
        where: { organizationId_userId: { organizationId, userId: user.id } },
      });
      const role = new FormData();
      role.set("membershipId", member.id);
      role.set("role", "CASHIER");
      expect(await updateOrganizationMemberRole(previous, role)).toMatchObject({ status: "success" });
      const stores = new FormData();
      stores.set("membershipId", member.id);
      stores.set("storeIds", sourceId);
      expect(await updateOrganizationMemberStores(previous, stores)).toMatchObject({ status: "success" });
      role.set("role", "WAREHOUSE_STAFF");
      expect(await updateOrganizationMemberRole(previous, role)).toMatchObject({ status: "error", message: expect.stringContaining("active warehouses") });
      stores.set("storeIds", destinationId);
      expect(await updateOrganizationMemberStores(previous, stores)).toMatchObject({ status: "success" });
      const registers = new FormData();
      registers.set("membershipId", member.id);
      registers.set("registerIds", register.id);
      expect(await updateOrganizationMemberRegisters(previous, registers)).toMatchObject({ status: "success" });
      expect(await updateOrganizationMemberRole(previous, role)).toMatchObject({ status: "error", message: expect.stringContaining("remove POS register") });
      registers.delete("registerIds");
      expect(await updateOrganizationMemberRegisters(previous, registers)).toMatchObject({ status: "success" });
      expect(await updateOrganizationMemberRole(previous, role)).toMatchObject({ status: "success" });
    } finally {
      await prisma.organizationMembership.deleteMany({ where: { organizationId, userId: user.id } });
      await prisma.user.delete({ where: { id: user.id } });
      await prisma.posRegister.delete({ where: { id: register.id } });
      await prisma.store.update({ where: { id: destinationId }, data: { type: "SHOP" } });
    }
  });
});
