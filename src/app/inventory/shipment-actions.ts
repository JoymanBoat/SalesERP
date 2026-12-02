"use server";

import { createHash } from "node:crypto";
import { InventoryMovementType, MembershipRole, Prisma } from "@prisma/client";
import { revalidatePath } from "next/cache";

import { getCurrentLocationAccess } from "@/lib/location-access";
import { canManageCatalog } from "@/lib/permissions";
import { prisma } from "@/lib/prisma";
import { stockShipmentSchema, stockShipmentSettlementSchema } from "@/lib/validation";
import { getMutationWorkspace } from "@/lib/workspace";

import type { InventoryActionState } from "./actions";

async function authorizeLocation(
  tx: Prisma.TransactionClient,
  organizationId: string,
  userId: string,
  storeId: string,
) {
  const access = await getCurrentLocationAccess(tx, organizationId, userId, storeId);
  if (!access || (!canManageCatalog(access.member.role)
    && !(access.member.role === MembershipRole.WAREHOUSE_STAFF && access.store.type === "WAREHOUSE"))) {
    throw new Error("SHIPMENT_ACCESS");
  }
  return access;
}

function hashRequest(payload: unknown) {
  return createHash("sha256").update(JSON.stringify(payload)).digest("hex");
}

async function isRepeatedRequest(
  tx: Prisma.TransactionClient,
  organizationId: string,
  key: string,
  actorId: string,
  payloadHash: string,
) {
  const request = await tx.stockShipmentRequest.findUnique({
    where: { organizationId_key: { organizationId, key } },
  });
  if (!request) return false;
  if (request.actorId !== actorId || request.payloadHash !== payloadHash) {
    throw new Error("SHIPMENT_KEY_REUSED");
  }
  return true;
}

async function saveRequest(
  tx: Prisma.TransactionClient,
  organizationId: string,
  key: string,
  actorId: string,
  payloadHash: string,
) {
  await tx.stockShipmentRequest.create({ data: { organizationId, key, actorId, payloadHash } });
}

function shipmentError(error: unknown): InventoryActionState {
  if (error instanceof Error) {
    const messages: Record<string, string> = {
      SHIPMENT_ACCESS: "You no longer have permission for this location.",
      SHIPMENT_DESTINATION: "Choose an active destination in your business.",
      SHIPMENT_VARIANT: "A selected product is no longer available for transfer.",
      SHIPMENT_STOCK: "There is not enough available stock for this transfer.",
      SHIPMENT_NOT_FOUND: "This transfer is not available at your active location.",
      SHIPMENT_QUANTITY: "That quantity exceeds the amount still in transit. Refresh and try again.",
      SHIPMENT_LOSS_ROLE: "Only a manager can record stock lost in transit.",
      SHIPMENT_KEY_REUSED: "This request was already used for different transfer details. Refresh and try again.",
    };
    if (messages[error.message]) return { status: "error", message: messages[error.message] };
  }
  console.error("Stock shipment operation failed.", error);
  return { status: "error", message: "The transfer could not be saved. Please try again." };
}

function revalidateShipmentPages() {
  revalidatePath("/inventory");
  revalidatePath("/dashboard");
}

export async function dispatchStockShipment(
  _previousState: InventoryActionState,
  formData: FormData,
): Promise<InventoryActionState> {
  const variantIds = formData.getAll("variantId");
  const quantities = formData.getAll("quantity");
  if (variantIds.length !== quantities.length) {
    return { status: "error", message: "Check the transfer lines." };
  }
  const parsed = stockShipmentSchema.safeParse({
    toStoreId: formData.get("toStoreId"),
    reason: formData.get("reason"),
    idempotencyKey: formData.get("idempotencyKey"),
    lines: variantIds.map((variantId, index) => ({ variantId, quantity: quantities[index] })),
  });
  if (!parsed.success) {
    return { status: "error", message: parsed.error.issues[0]?.message ?? "Check the transfer details." };
  }

  const { organization, membership, store } = await getMutationWorkspace(formData, { allowWarehouseStaff: true, feature: "inventory", operation: "change" });
  if (formData.get("workspaceStoreId") !== store.id) {
    return { status: "error", message: "Your active location changed. Refresh the page before dispatching." };
  }
  const { toStoreId, reason, idempotencyKey } = parsed.data;
  const lines = [...parsed.data.lines].sort((a, b) => a.variantId.localeCompare(b.variantId));
  if (toStoreId === store.id) {
    return { status: "error", message: "Choose a destination different from the active source location." };
  }
  const payloadHash = hashRequest({ action: "dispatch", source: store.id, toStoreId, reason, lines });
  try {
    await prisma.$transaction(async (tx) => {
      await tx.$queryRaw`SELECT "id" FROM "Organization" WHERE "id" = ${organization.id} FOR UPDATE`;
      const { store: source } = await authorizeLocation(tx, organization.id, membership.userId, store.id);
      if (await isRepeatedRequest(tx, organization.id, idempotencyKey, membership.userId, payloadHash)) return;
      const destination = await tx.store.findFirst({
        where: { id: toStoreId, organizationId: organization.id, active: true },
        select: { id: true, name: true },
      });
      if (!destination) throw new Error("SHIPMENT_DESTINATION");
      const variants = await tx.productVariant.findMany({
        where: {
          organizationId: organization.id,
          id: { in: lines.map(({ variantId }) => variantId) },
          trackInventory: true,
          product: { archivedAt: null },
        },
        select: { id: true },
      });
      if (variants.length !== lines.length) throw new Error("SHIPMENT_VARIANT");

      const shipment = await tx.stockShipment.create({
        data: {
          organizationId: organization.id,
          fromStoreId: source.id,
          toStoreId: destination.id,
          createdById: membership.userId,
          reason,
          items: { create: lines.map(({ variantId, quantity }) => ({ variantId, quantity })) },
        },
        select: { id: true },
      });
      for (const { variantId, quantity } of lines) {
        await tx.$queryRaw`
          SELECT "id" FROM "InventoryLevel"
          WHERE "organizationId" = ${organization.id} AND "storeId" = ${source.id} AND "variantId" = ${variantId}
          FOR UPDATE
        `;
        const level = await tx.inventoryLevel.findFirst({
          where: { organizationId: organization.id, storeId: source.id, variantId },
          select: { id: true, quantity: true, reserved: true },
        });
        if (!level || level.quantity - level.reserved < quantity) throw new Error("SHIPMENT_STOCK");
        const updated = await tx.inventoryLevel.updateMany({
          where: { id: level.id, quantity: { gte: level.reserved + quantity }, reserved: level.reserved },
          data: { quantity: { decrement: quantity } },
        });
        if (updated.count !== 1) throw new Error("SHIPMENT_STOCK");
        await tx.inventoryMovement.create({
          data: {
            organizationId: organization.id, storeId: source.id, variantId,
            createdById: membership.userId, type: InventoryMovementType.TRANSFER_OUT,
            quantityDelta: -quantity, reason: `Transfer to ${destination.name}: ${reason}`, reference: shipment.id,
          },
        });
      }
      await tx.auditLog.create({
        data: {
          organizationId: organization.id, actorId: membership.userId,
          action: "inventory.shipment_dispatched", entityType: "StockShipment", entityId: shipment.id,
          details: { fromStoreId: source.id, toStoreId: destination.id, reason, lines },
        },
      });
      await saveRequest(tx, organization.id, idempotencyKey, membership.userId, payloadHash);
    }, { maxWait: 10_000, timeout: 30_000 });
    revalidateShipmentPages();
    return { status: "success", message: "Stock dispatched. It remains in transit until received or recorded lost." };
  } catch (error) {
    return shipmentError(error);
  }
}

async function settleStockShipment(
  formData: FormData,
  operation: "receive" | "loss",
): Promise<InventoryActionState> {
  const parsed = stockShipmentSettlementSchema.safeParse({
    shipmentId: formData.get("shipmentId"),
    itemId: formData.get("itemId"),
    quantity: formData.get("quantity"),
    reason: formData.get("reason"),
    idempotencyKey: formData.get("idempotencyKey"),
  });
  if (!parsed.success) {
    return { status: "error", message: parsed.error.issues[0]?.message ?? "Check the transfer details." };
  }
  const { organization, membership, store } = await getMutationWorkspace(formData, { allowWarehouseStaff: true, feature: "inventory", operation: "change" });
  if (formData.get("workspaceStoreId") !== store.id) {
    return { status: "error", message: "Your active location changed. Refresh the page before recording this transfer." };
  }
  const { shipmentId, itemId, quantity, reason, idempotencyKey } = parsed.data;
  const payloadHash = hashRequest({ action: operation, storeId: store.id, shipmentId, itemId, quantity, reason });
  try {
    await prisma.$transaction(async (tx) => {
      await tx.$queryRaw`SELECT "id" FROM "Organization" WHERE "id" = ${organization.id} FOR UPDATE`;
      const { member, store: currentStore } = await authorizeLocation(tx, organization.id, membership.userId, store.id);
      if (operation === "loss" && member.role === MembershipRole.WAREHOUSE_STAFF) throw new Error("SHIPMENT_LOSS_ROLE");
      if (await isRepeatedRequest(tx, organization.id, idempotencyKey, membership.userId, payloadHash)) return;
      const shipment = await tx.stockShipment.findFirst({
        where: {
          id: shipmentId, organizationId: organization.id,
          ...(operation === "receive"
            ? { toStoreId: currentStore.id }
            : { OR: [{ fromStoreId: currentStore.id }, { toStoreId: currentStore.id }] }),
        },
        include: { fromStore: { select: { name: true } }, items: { where: { id: itemId } } },
      });
      const item = shipment?.items[0];
      if (!shipment || !item) throw new Error("SHIPMENT_NOT_FOUND");
      if (quantity > item.quantity - item.receivedQuantity - item.lostQuantity) throw new Error("SHIPMENT_QUANTITY");
      await tx.stockShipmentItem.update({
        where: { id: item.id },
        data: operation === "receive"
          ? { receivedQuantity: { increment: quantity } }
          : { lostQuantity: { increment: quantity } },
      });
      if (operation === "receive") {
        await tx.inventoryLevel.upsert({
          where: { storeId_variantId: { storeId: currentStore.id, variantId: item.variantId } },
          create: { organizationId: organization.id, storeId: currentStore.id, variantId: item.variantId, quantity },
          update: { quantity: { increment: quantity } },
        });
        await tx.inventoryMovement.create({
          data: {
            organizationId: organization.id, storeId: currentStore.id, variantId: item.variantId,
            createdById: membership.userId, type: InventoryMovementType.TRANSFER_IN,
            quantityDelta: quantity, reason: `Transfer from ${shipment.fromStore.name}: ${reason}`, reference: shipment.id,
          },
        });
      }
      await tx.auditLog.create({
        data: {
          organizationId: organization.id, actorId: membership.userId,
          action: operation === "receive" ? "inventory.shipment_received" : "inventory.shipment_loss",
          entityType: "StockShipment", entityId: shipment.id,
          details: { itemId: item.id, variantId: item.variantId, storeId: currentStore.id, quantity, reason },
        },
      });
      await saveRequest(tx, organization.id, idempotencyKey, membership.userId, payloadHash);
    }, { maxWait: 10_000, timeout: 30_000 });
    revalidateShipmentPages();
    return { status: "success", message: operation === "receive" ? "Transfer receipt recorded." : "Transfer loss recorded." };
  } catch (error) {
    return shipmentError(error);
  }
}

export async function receiveStockShipment(_previousState: InventoryActionState, formData: FormData) {
  return settleStockShipment(formData, "receive");
}

export async function recordStockShipmentLoss(_previousState: InventoryActionState, formData: FormData) {
  return settleStockShipment(formData, "loss");
}
