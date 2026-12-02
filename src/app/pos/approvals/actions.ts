"use server";

import { MembershipRole, OrderStatus, Prisma } from "@prisma/client";
import { revalidatePath } from "next/cache";
import { z } from "zod";

import { refundSale, returnSaleItems, voidSale, type PosActionState } from "@/app/pos/actions";
import { getCurrentLocationAccess } from "@/lib/location-access";
import { canManagePricing } from "@/lib/permissions";
import { samePosApprovalPayload } from "@/lib/pos-approval";
import { prisma } from "@/lib/prisma";
import { refundSchema, saleReturnSchema, voidSaleSchema } from "@/lib/validation";
import { getMutationWorkspace } from "@/lib/workspace";

function readLines(value: FormDataEntryValue | null): unknown {
  if (typeof value !== "string") return null;
  try { return JSON.parse(value) as unknown; } catch { return null; }
}

export async function requestPosApproval(_state: PosActionState, formData: FormData): Promise<PosActionState> {
  const type = z.enum(["REFUND", "RETURN", "VOID"]).safeParse(formData.get("type"));
  const key = z.string().uuid().safeParse(formData.get("idempotencyKey"));
  if (!type.success || !key.success) return { status: "error", message: "Refresh and try again." };
  const fields = { orderId: formData.get("orderId"), reason: formData.get("reason"), amount: formData.get("amount"), idempotencyKey: key.data, lines: readLines(formData.get("lines")) };
  const parsed = type.data === "REFUND" ? refundSchema.safeParse(fields) : type.data === "RETURN" ? saleReturnSchema.safeParse(fields) : voidSaleSchema.safeParse(fields);
  if (!parsed.success) return { status: "error", message: parsed.error.issues[0]?.message ?? "Check the request." };
  const { organization, membership, store, register } = await getMutationWorkspace(formData, { feature: "pos", operation: "change" });
  if (membership.role !== MembershipRole.CASHIER || !register) return { status: "error", message: "Only an assigned cashier can submit this request." };
  try {
    await prisma.$transaction(async (tx) => {
      await tx.$queryRaw`SELECT "id" FROM "Organization" WHERE "id" = ${organization.id} FOR UPDATE`;
      const access = await getCurrentLocationAccess(tx, organization.id, membership.userId, store.id);
      if (!access || access.member.role !== MembershipRole.CASHIER) throw new Error("ACCESS");
      const activeRegister = await tx.posRegister.findFirst({ where: { id: register.id, organizationId: organization.id, storeId: store.id, active: true, assignments: { some: { membership: { userId: membership.userId, organizationId: organization.id } } } }, select: { id: true } });
      if (!activeRegister) throw new Error("ACCESS");
      const existing = await tx.posApprovalRequest.findUnique({ where: { organizationId_requestKey: { organizationId: organization.id, requestKey: key.data } } });
      if (existing) {
        if (existing.requestedById !== membership.userId || existing.type !== type.data || !samePosApprovalPayload(existing.payload, parsed.data)) throw new Error("DUPLICATE");
        return;
      }
      const order = await tx.order.findFirst({ where: {
        id: parsed.data.orderId, organizationId: organization.id, storeId: store.id,
        ...(type.data === "VOID" ? { status: OrderStatus.DRAFT, registerShift: { is: { registerId: register.id } } } : { status: { in: [OrderStatus.PAID, OrderStatus.PARTIALLY_REFUNDED] } }),
      }, select: { id: true } });
      if (!order) throw new Error("ORDER");
      const request = await tx.posApprovalRequest.create({ data: { organizationId: organization.id, storeId: store.id, registerId: register.id, orderId: order.id, requestedById: membership.userId, type: type.data, requestKey: key.data, payload: parsed.data as Prisma.InputJsonValue } });
      await tx.auditLog.create({ data: { organizationId: organization.id, actorId: membership.userId, action: "pos.approval_requested", entityType: "PosApprovalRequest", entityId: request.id, details: { type: type.data, orderId: order.id, payload: parsed.data as Prisma.InputJsonValue } } });
    });
    revalidatePath("/pos/approvals");
    return { status: "success", message: "Request submitted. No transaction has been changed." };
  } catch (error) {
    if (error instanceof Error && error.message === "ACCESS") return { status: "error", message: "Your location or register access has changed." };
    if (error instanceof Error && error.message === "ORDER") return { status: "error", message: "This sale is no longer available for that operation." };
    if (error instanceof Error && error.message === "DUPLICATE") return { status: "error", message: "This request key has already been used with different details." };
    console.error("POS approval request failed.", error);
    return { status: "error", message: "The approval request could not be submitted." };
  }
}

export async function decidePosApproval(_state: PosActionState, formData: FormData): Promise<PosActionState> {
  const parsed = z.object({ id: z.string().cuid(), decision: z.enum(["approve", "reject"]) }).safeParse({ id: formData.get("id"), decision: formData.get("decision") });
  if (!parsed.success) return { status: "error", message: "Invalid approval request." };
  const { organization, membership, store, register } = await getMutationWorkspace(formData, { feature: "pos", operation: "change" });
  if (!canManagePricing(membership.role) || !register) return { status: "error", message: "An owner or manager with register access must decide this request." };
  if (parsed.data.decision === "reject") {
    try {
      await prisma.$transaction(async (tx) => {
        await tx.$queryRaw`SELECT "id" FROM "Organization" WHERE "id" = ${organization.id} FOR UPDATE`;
        const access = await getCurrentLocationAccess(tx, organization.id, membership.userId, store.id);
        if (!access || !canManagePricing(access.member.role)) throw new Error("ACCESS");
        const result = await tx.posApprovalRequest.updateMany({ where: { id: parsed.data.id, organizationId: organization.id, storeId: store.id, status: "PENDING" }, data: { status: "REJECTED", decidedById: membership.userId, decidedAt: new Date() } });
        if (result.count !== 1) throw new Error("STALE");
        await tx.auditLog.create({ data: { organizationId: organization.id, actorId: membership.userId, action: "pos.approval_rejected", entityType: "PosApprovalRequest", entityId: parsed.data.id } });
      });
      revalidatePath("/pos/approvals");
      return { status: "success", message: "Request rejected. No transaction was changed." };
    } catch (error) {
      if (error instanceof Error && ["ACCESS", "STALE"].includes(error.message)) return { status: "error", message: "This request is no longer available or your access changed." };
      console.error("POS approval rejection failed.", error);
      return { status: "error", message: "The request could not be rejected." };
    }
  }
  const request = await prisma.posApprovalRequest.findFirst({ where: { id: parsed.data.id, organizationId: organization.id, storeId: store.id, status: "PENDING" } });
  if (!request) return { status: "error", message: "This request is no longer pending." };
  if (request.registerId !== register.id) return { status: "error", message: "Select the register used for this request, then try again." };
  const data = request.type === "REFUND" ? refundSchema.safeParse(request.payload) : request.type === "RETURN" ? saleReturnSchema.safeParse(request.payload) : request.type === "VOID" ? voidSaleSchema.safeParse(request.payload) : null;
  if (!data?.success) return { status: "error", message: "The saved request is invalid. Reject it and submit a new request." };
  const actionForm = new FormData();
  actionForm.set("workspaceOrganizationId", organization.id);
  actionForm.set("approvalRequestId", request.id);
  for (const [key, value] of Object.entries(data.data)) actionForm.set(key, typeof value === "string" ? value : JSON.stringify(value));
  const result = request.type === "REFUND" ? await refundSale(_state, actionForm) : request.type === "RETURN" ? await returnSaleItems(_state, actionForm) : await voidSale(_state, actionForm);
  revalidatePath("/pos/approvals");
  return result;
}
