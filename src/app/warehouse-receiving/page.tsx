import { MembershipRole, PurchaseOrderStatus } from "@prisma/client";
import Link from "next/link";

import { WarehouseReceiptForm } from "@/components/warehouse-receipt-form";
import { WorkspaceShell } from "@/components/workspace-shell";
import { getPageCount, parsePage } from "@/lib/pagination";
import { prisma } from "@/lib/prisma";
import { getWorkspace } from "@/lib/workspace";

const pageSize = 20;

export default async function WarehouseReceivingPage({
  searchParams,
}: {
  searchParams: Promise<{ page?: string }>;
}) {
  const { session, membership, organization, store } = await getWorkspace({
    allowedRoles: [MembershipRole.WAREHOUSE_STAFF],
    allowWarehouseStaff: true,
    feature: "purchasing",
    operation: "view",
  });
  const where = {
    organizationId: organization.id,
    storeId: store.id,
    status: { in: [PurchaseOrderStatus.ORDERED, PurchaseOrderStatus.PARTIALLY_RECEIVED] },
  };
  const count = await prisma.purchaseOrder.count({ where });
  const pageCount = getPageCount(count, pageSize);
  const page = Math.min(parsePage((await searchParams).page), pageCount);
  const orders = await prisma.purchaseOrder.findMany({
    where,
    orderBy: [{ createdAt: "desc" }, { id: "desc" }],
    skip: (page - 1) * pageSize,
    take: pageSize,
    select: {
      id: true,
      number: true,
      supplier: { select: { businessName: true } },
      items: {
        orderBy: { id: "asc" },
        select: { id: true, productName: true, sku: true, orderedQuantity: true, receivedQuantity: true },
      },
    },
  });

  return (
    <WorkspaceShell
      activeSection="purchasing"
      membershipId={membership.id}
      organizationId={organization.id}
      currency={organization.currency}
      organizationName={organization.name}
      role={membership.role}
      storeId={store.id}
      storeName={store.name}
      userName={session.user.name ?? session.user.email ?? "User"}
    >
      <header className="workspace-header">
        <div>
          <p className="breadcrumbs"><Link href="/inventory">Inventory</Link> / Supplier receiving</p>
          <h1>Supplier receiving</h1>
          <p className="header-note">Receive deliveries ordered for {store.name}.</p>
        </div>
      </header>
      <div className="section-heading">
        <div><p className="eyebrow">Incoming stock</p><h2>Open purchase orders</h2></div>
        <span className="data-source-note">{count.toLocaleString("en-GH")} open orders</span>
      </div>
      <section className="purchase-order-list" aria-label="Open purchase orders">
        {orders.map((order) => (
          <article className="purchase-order-card" key={order.id}>
            <h3>PO #{order.number} · {order.supplier.businessName}</h3>
            <WarehouseReceiptForm
              key={order.items.map((item) => `${item.id}:${item.receivedQuantity}`).join(",")}
              orderId={order.id}
              storeId={store.id}
              items={order.items}
            />
          </article>
        ))}
        {orders.length === 0 && <p className="permission-note">There are no open purchase orders for this location.</p>}
        {pageCount > 1 && (
          <nav className="customer-directory-pagination" aria-label="Purchase order pages">
            {page > 1 && <Link className="button-quiet" href={`/warehouse-receiving?page=${page - 1}`}>Previous</Link>}
            <span>Page {page} of {pageCount}</span>
            {page < pageCount && <Link className="button-quiet" href={`/warehouse-receiving?page=${page + 1}`}>Next</Link>}
          </nav>
        )}
      </section>
    </WorkspaceShell>
  );
}
