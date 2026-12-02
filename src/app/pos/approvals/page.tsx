import { MembershipRole } from "@prisma/client";
import Link from "next/link";

import { PosApprovalDecision } from "@/components/pos-approval-decision";
import { WorkspaceShell } from "@/components/workspace-shell";
import { getPageCount, parsePage } from "@/lib/pagination";
import { canManagePricing } from "@/lib/permissions";
import { prisma } from "@/lib/prisma";
import { refundSchema, saleReturnSchema, voidSaleSchema } from "@/lib/validation";
import { getWorkspace } from "@/lib/workspace";

export default async function PosApprovalsPage({ searchParams }: { searchParams: Promise<{ page?: string }> }) {
  const { session, membership, organization, store } = await getWorkspace({ allowedRoles: [MembershipRole.OWNER, MembershipRole.MANAGER, MembershipRole.CASHIER], feature: "pos", operation: "view" });
  const canDecide = canManagePricing(membership.role);
  const where = { organizationId: organization.id, storeId: store.id, ...(canDecide ? { status: "PENDING" } : { requestedById: membership.userId }) };
  const count = await prisma.posApprovalRequest.count({ where });
  const pageCount = getPageCount(count, 25);
  const page = Math.min(parsePage((await searchParams).page), pageCount);
  const requests = await prisma.posApprovalRequest.findMany({
    where,
    include: { order: { select: { number: true, items: { select: { id: true, productName: true, sku: true } } } }, register: { select: { name: true } }, requestedBy: { select: { name: true, email: true } } },
    orderBy: [{ createdAt: "desc" }, { id: "desc" }],
    skip: (page - 1) * 25,
    take: 25,
  });
  return <WorkspaceShell activeSection="pos" membershipId={membership.id} organizationId={organization.id} organizationName={organization.name} storeId={store.id} storeName={store.name} currency={organization.currency} userName={session.user.name ?? session.user.email ?? "User"} role={membership.role}>
    <header className="workspace-header"><div><p className="breadcrumbs"><Link href="/pos">Point of sale</Link> / Approvals</p><h1>Approval requests</h1><p className="header-note">Select the request's register before approving. Approvals apply the operation immediately; requests can become stale.</p><Link className="report-export-link workspace-back-link" href="/pos">Back to point of sale</Link></div></header>
    <section className="data-panel movement-panel"><div className="movement-list">
      {requests.map((request) => {
        const refund = request.type === "REFUND" ? refundSchema.safeParse(request.payload) : null;
        const returned = request.type === "RETURN" ? saleReturnSchema.safeParse(request.payload) : null;
        const voided = request.type === "VOID" ? voidSaleSchema.safeParse(request.payload) : null;
        const details = refund?.success ? refund.data : returned?.success ? returned.data : voided?.success ? voided.data : null;
        return <article className="movement-item" key={request.id}><div>
          <strong>Sale #{request.order.number} · {request.type} · {request.status}</strong>
          <span>{request.register.name} · {request.requestedBy.name ?? request.requestedBy.email} · {new Intl.DateTimeFormat("en-GH", { dateStyle: "medium", timeStyle: "short", timeZone: organization.timezone }).format(request.createdAt)}</span>
          {details ? <span>Reason: {details.reason}</span> : <span>Invalid request data; reject this request.</span>}
          {refund?.success && <span>Amount: {refund.data.amount} GHS</span>}
          {returned?.success && returned.data.lines.map((line) => {
            const item = request.order.items.find(({ id }) => id === line.itemId);
            return <span key={line.itemId}>{item ? `${item.productName} · ${item.sku}` : "Unavailable item"} · quantity {line.quantity} · {line.restock ? "restock" : "do not restock"}</span>;
          })}
          {canDecide && request.status === "PENDING" && <PosApprovalDecision id={request.id} />}
        </div></article>;
      })}
      {requests.length === 0 && <p className="movement-empty">No approval requests at this location.</p>}
    </div><p>Page {page} of {pageCount} · {count} requests</p>
    {page > 1 && <Link href={`/pos/approvals?page=${page - 1}`}>Previous</Link>}{" "}
    {page < pageCount && <Link href={`/pos/approvals?page=${page + 1}`}>Next</Link>}</section>
  </WorkspaceShell>;
}
