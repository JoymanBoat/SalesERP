import { MembershipRole } from "@prisma/client";

import { prisma } from "@/lib/prisma";
import { getWorkspace } from "@/lib/workspace";

export async function GET(request: Request, { params }: { params: Promise<{ id: string }> }) {
  const url = new URL(request.url);
  const organizationId = url.searchParams.get("workspaceOrganizationId");
  const storeId = url.searchParams.get("storeId");
  if (!organizationId || !storeId) return new Response("Invalid request.", { status: 400 });
  const { organization, store } = await getWorkspace({ allowedRoles: [MembershipRole.OWNER, MembershipRole.MANAGER, MembershipRole.ACCOUNTANT], organizationId, operation: "view" });
  if (store.id !== storeId) return new Response("Location changed. Refresh and try again.", { status: 409 });
  const { id } = await params;
  const expense = await prisma.expense.findFirst({ where: { id, organizationId: organization.id, storeId: store.id }, select: { receipt: true, receiptType: true } });
  if (!expense?.receipt || !expense.receiptType) return new Response("Receipt not found.", { status: 404 });
  const extension = expense.receiptType === "image/png" ? "png" : expense.receiptType === "image/jpeg" ? "jpg" : "pdf";
  return new Response(new Uint8Array(expense.receipt), { headers: {
    "Content-Type": expense.receiptType,
    "Content-Disposition": `attachment; filename="expense-receipt.${extension}"`,
    "X-Content-Type-Options": "nosniff",
    "Cache-Control": "private, no-store",
  } });
}
