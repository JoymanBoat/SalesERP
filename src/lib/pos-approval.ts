import { MembershipRole, Prisma } from "@prisma/client";

import { getCurrentLocationAccess } from "@/lib/location-access";
import { canManagePricing } from "@/lib/permissions";

function canonical(value: unknown): string {
  if (Array.isArray(value)) return `[${value.map(canonical).join(",")}]`;
  if (value !== null && typeof value === "object") {
    return `{${Object.entries(value).sort(([a], [b]) => a.localeCompare(b)).map(([key, item]) => `${JSON.stringify(key)}:${canonical(item)}`).join(",")}}`;
  }
  return JSON.stringify(value);
}

export function samePosApprovalPayload(left: unknown, right: unknown) {
  return canonical(left) === canonical(right);
}

export async function beginPosApproval(
  tx: Prisma.TransactionClient,
  requestId: FormDataEntryValue | null,
  context: { organizationId: string; storeId: string; registerId: string; userId: string },
  type: "REFUND" | "RETURN" | "VOID",
  payload: object,
) {
  if (requestId !== null && (typeof requestId !== "string" || requestId.length > 40)) throw new Error("POS_APPROVAL_INVALID");
  await tx.$queryRaw`SELECT "id" FROM "Organization" WHERE "id" = ${context.organizationId} FOR UPDATE`;
  const access = await getCurrentLocationAccess(tx, context.organizationId, context.userId, context.storeId);
  if (!access || !canManagePricing(access.member.role)) throw new Error("POS_APPROVAL_INVALID");
  const register = await tx.posRegister.findFirst({
    where: {
      id: context.registerId, organizationId: context.organizationId, storeId: context.storeId, active: true,
      ...(access.member.role === MembershipRole.OWNER ? {} : { assignments: { some: { membership: { userId: context.userId, organizationId: context.organizationId } } } }),
    },
    select: { id: true },
  });
  if (!register) throw new Error("POS_APPROVAL_INVALID");
  if (requestId === null) return null;
  await tx.$queryRaw`SELECT "id" FROM "PosApprovalRequest" WHERE "id" = ${requestId} AND "organizationId" = ${context.organizationId} FOR UPDATE`;
  const request = await tx.posApprovalRequest.findFirst({ where: { id: requestId, organizationId: context.organizationId, storeId: context.storeId, registerId: context.registerId, status: "PENDING", type } });
  if (!request || !samePosApprovalPayload(request.payload, payload)) throw new Error("POS_APPROVAL_INVALID");
  return request.id;
}

export async function finishPosApproval(tx: Prisma.TransactionClient, requestId: string | null, userId: string) {
  if (!requestId) return;
  await tx.posApprovalRequest.update({ where: { id: requestId }, data: { status: "APPROVED", decidedById: userId, decidedAt: new Date() } });
  await tx.auditLog.create({ data: { organizationId: (await tx.posApprovalRequest.findUniqueOrThrow({ where: { id: requestId }, select: { organizationId: true } })).organizationId, actorId: userId, action: "pos.approval_approved", entityType: "PosApprovalRequest", entityId: requestId } });
}
