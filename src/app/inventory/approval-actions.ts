"use server";

import { createHash } from "node:crypto";
import { InventoryMovementType, MembershipRole, StockApprovalStatus, StockApprovalType } from "@prisma/client";
import { revalidatePath } from "next/cache";
import { z } from "zod";

import { getCurrentLocationAccess } from "@/lib/location-access";
import { canManageCatalog, canManagePricing } from "@/lib/permissions";
import { prisma } from "@/lib/prisma";
import { damagedStockSchema, inventoryAdjustmentSchema, inventoryCountSchema } from "@/lib/validation";
import { getMutationWorkspace } from "@/lib/workspace";

import type { InventoryActionState } from "./actions";

function approvalError(error: unknown): InventoryActionState {
  if (error instanceof Error) {
    const messages: Record<string, string> = {
      ACCESS: "You no longer have permission for this warehouse.",
      NOT_FOUND: "That stock item or request is no longer available at this location.",
      STALE: "Stock changed since this count was opened. Reject this request and submit a fresh count.",
      STALE_FORM: "Stock changed since this count was opened. Refresh and submit a fresh count.",
      STOCK: "There is not enough available stock for this request.",
      DECIDED: "This request has already been decided. Refresh to see its status.",
      KEY: "This request was already submitted with different details. Refresh and try again.",
    };
    if (messages[error.message]) return { status: "error", message: messages[error.message] };
  }
  console.error("Stock approval operation failed.", error);
  return { status: "error", message: "The stock request could not be saved. Please try again." };
}

async function submitRequest(formData: FormData, type: StockApprovalType): Promise<InventoryActionState> {
  const common = {
    variantId: formData.get("variantId"),
    reason: formData.get("reason"),
    quantityDelta: formData.get("quantityDelta"),
    quantity: formData.get("quantity"),
    expectedQuantity: formData.get("expectedQuantity"),
    countedQuantity: formData.get("countedQuantity"),
  };
  const parsed = type === "ADJUSTMENT" ? inventoryAdjustmentSchema.safeParse(common)
    : type === "DAMAGE" ? damagedStockSchema.safeParse(common)
      : inventoryCountSchema.safeParse(common);
  const key = z.string().uuid().safeParse(formData.get("idempotencyKey"));
  const revision = z.string().regex(/^\d{1,18}$/).safeParse(formData.get("stockRevision"));
  const levelId = z.string().cuid().safeParse(formData.get("inventoryLevelId"));
  if (!parsed.success) return { status: "error", message: parsed.error.issues[0]?.message ?? "Check the stock request." };
  if (!key.success || (type === "COUNT" && (!revision.success || !levelId.success))) {
    return { status: "error", message: "This form is out of date. Refresh and try again." };
  }
  const data = parsed.data;
  const quantity = "quantityDelta" in data ? data.quantityDelta : "countedQuantity" in data ? data.countedQuantity : data.quantity;
  const expectedQuantity = "expectedQuantity" in data ? data.expectedQuantity : null;
  const stockRevision = type === "COUNT" && revision.success ? BigInt(revision.data) : null;
  const inventoryLevelId = type === "COUNT" && levelId.success ? levelId.data : null;
  const { organization, membership, store } = await getMutationWorkspace(formData, { allowWarehouseStaff: true, feature: "inventory", operation: "change" });
  if (formData.get("workspaceStoreId") !== store.id) return { status: "error", message: "Your active location changed. Refresh and try again." };
  const payloadHash = createHash("sha256").update(JSON.stringify({ type, storeId: store.id, ...data, stockRevision: stockRevision?.toString(), inventoryLevelId })).digest("hex");
  try {
    await prisma.$transaction(async (tx) => {
      await tx.$queryRaw`SELECT "id" FROM "Organization" WHERE "id" = ${organization.id} FOR UPDATE`;
      const access = await getCurrentLocationAccess(tx, organization.id, membership.userId, store.id);
      if (!access || !(
        (access.member.role === MembershipRole.WAREHOUSE_STAFF && access.store.type === "WAREHOUSE")
        || (type === "DAMAGE" && access.member.role === MembershipRole.INVENTORY_MANAGER)
      )) throw new Error("ACCESS");
      const existing = await tx.stockApprovalRequest.findUnique({ where: { organizationId_requestKey: { organizationId: organization.id, requestKey: key.data } } });
      if (existing) {
        if (existing.requestedById !== membership.userId || existing.payloadHash !== payloadHash) throw new Error("KEY");
        return;
      }
      await tx.$queryRaw`SELECT "id" FROM "InventoryLevel" WHERE "organizationId" = ${organization.id} AND "storeId" = ${store.id} AND "variantId" = ${data.variantId} FOR UPDATE`;
      const level = await tx.inventoryLevel.findFirst({
        where: { organizationId: organization.id, storeId: store.id, variantId: data.variantId },
        include: { variant: { include: { product: true } } },
      });
      if (!level || level.variant.product.archivedAt || !level.variant.trackInventory) throw new Error("NOT_FOUND");
      if (type === "COUNT" && (level.id !== inventoryLevelId || level.stockRevision !== stockRevision || level.quantity !== expectedQuantity)) throw new Error("STALE_FORM");
      if (type === "COUNT" && quantity < level.reserved) throw new Error("STOCK");
      if (type === "DAMAGE" && level.quantity - level.reserved < quantity) throw new Error("STOCK");
      const request = await tx.stockApprovalRequest.create({
        data: { organizationId: organization.id, storeId: store.id, variantId: data.variantId, requestedById: membership.userId, requestKey: key.data, payloadHash, type, quantity, expectedQuantity, stockRevision, inventoryLevelId, reason: data.reason },
      });
      await tx.auditLog.create({ data: {
        organizationId: organization.id, actorId: membership.userId, action: "inventory.stock_request_submitted",
        entityType: "StockApprovalRequest", entityId: request.id,
        details: { storeId: store.id, variantId: data.variantId, type, quantity, expectedQuantity, reason: data.reason },
      } });
    });
    revalidatePath("/inventory");
    return { status: "success", message: "Request submitted for approval. Stock has not changed." };
  } catch (error) {
    return approvalError(error);
  }
}

export async function requestStockAdjustment(_state: InventoryActionState, formData: FormData) {
  return submitRequest(formData, StockApprovalType.ADJUSTMENT);
}

export async function requestStockCount(_state: InventoryActionState, formData: FormData) {
  return submitRequest(formData, StockApprovalType.COUNT);
}

export async function requestDamageWriteOff(_state: InventoryActionState, formData: FormData) {
  return submitRequest(formData, StockApprovalType.DAMAGE);
}

export async function decideStockRequest(_state: InventoryActionState, formData: FormData): Promise<InventoryActionState> {
  const parsed = z.object({ requestId: z.string().cuid(), decision: z.enum(["approve", "reject"]) }).safeParse({
    requestId: formData.get("requestId"), decision: formData.get("decision"),
  });
  if (!parsed.success) return { status: "error", message: "Select a valid request and decision." };
  const { organization, membership, store } = await getMutationWorkspace(formData, { feature: "inventory", operation: "change" });
  if (formData.get("workspaceStoreId") !== store.id) return { status: "error", message: "Your active location changed. Refresh and try again." };
  try {
    await prisma.$transaction(async (tx) => {
      await tx.$queryRaw`SELECT "id" FROM "Organization" WHERE "id" = ${organization.id} FOR UPDATE`;
      const access = await getCurrentLocationAccess(tx, organization.id, membership.userId, store.id);
      if (!access || !canManageCatalog(access.member.role)) throw new Error("ACCESS");
      const request = await tx.stockApprovalRequest.findFirst({ where: { id: parsed.data.requestId, organizationId: organization.id, storeId: store.id } });
      if (!request) throw new Error("NOT_FOUND");
      if (request.type === "DAMAGE" ? !canManagePricing(access.member.role) : access.store.type !== "WAREHOUSE") throw new Error("ACCESS");
      if (request.status !== StockApprovalStatus.PENDING) throw new Error("DECIDED");
      if (request.requestedById === membership.userId) throw new Error("ACCESS");
      let quantityDelta = 0;
      if (parsed.data.decision === "approve") {
        await tx.$queryRaw`SELECT "id" FROM "InventoryLevel" WHERE "organizationId" = ${organization.id} AND "storeId" = ${store.id} AND "variantId" = ${request.variantId} FOR UPDATE`;
        const level = await tx.inventoryLevel.findFirst({
          where: { organizationId: organization.id, storeId: store.id, variantId: request.variantId },
          include: { variant: { include: { product: true } } },
        });
        if (!level || level.variant.product.archivedAt || !level.variant.trackInventory) throw new Error("NOT_FOUND");
        if (request.type === "COUNT" && (level.id !== request.inventoryLevelId || level.stockRevision !== request.stockRevision || level.quantity !== request.expectedQuantity)) throw new Error("STALE");
        quantityDelta = request.type === "COUNT" ? request.quantity - level.quantity : request.type === "DAMAGE" ? -request.quantity : request.quantity;
        const currentOrganization = await tx.organization.findUniqueOrThrow({ where: { id: organization.id }, select: { allowNegativeStock: true } });
        if (request.type === "COUNT" && request.quantity < level.reserved) throw new Error("STOCK");
        if (request.type === "DAMAGE" && level.quantity - level.reserved < request.quantity) throw new Error("STOCK");
        if (request.type === "ADJUSTMENT" && !currentOrganization.allowNegativeStock && level.quantity - level.reserved + quantityDelta < 0) throw new Error("STOCK");
        if (quantityDelta !== 0) {
          await tx.inventoryLevel.update({ where: { id: level.id }, data: { quantity: { increment: quantityDelta } } });
          await tx.inventoryMovement.create({ data: {
            organizationId: organization.id, storeId: store.id, variantId: request.variantId,
            createdById: membership.userId, type: request.type === "DAMAGE" ? InventoryMovementType.DAMAGE : InventoryMovementType.ADJUSTMENT,
            quantityDelta, reason: `${request.type === "COUNT" ? "Cycle count: " : request.type === "DAMAGE" ? "Damaged stock: " : ""}${request.reason}`, reference: request.id,
          } });
        }
      }
      await tx.stockApprovalRequest.update({
        where: { id: request.id },
        data: { status: parsed.data.decision === "approve" ? "APPROVED" : "REJECTED", decidedAt: new Date(), decidedById: membership.userId },
      });
      await tx.auditLog.create({ data: {
        organizationId: organization.id, actorId: membership.userId, action: `inventory.stock_request_${parsed.data.decision === "approve" ? "approved" : "rejected"}`,
        entityType: "StockApprovalRequest", entityId: request.id,
        details: { storeId: store.id, variantId: request.variantId, requestedById: request.requestedById, type: request.type, quantity: request.quantity, quantityDelta, reason: request.reason },
      } });
    });
    revalidatePath("/inventory");
    revalidatePath("/dashboard");
    return { status: "success", message: parsed.data.decision === "approve" ? "Request approved." : "Request rejected. Stock was not changed." };
  } catch (error) {
    return approvalError(error);
  }
}
