import { randomUUID } from "node:crypto";
import { InventoryMovementType, MembershipRole, Prisma } from "@prisma/client";
import Link from "next/link";

import { InventoryAdjustmentForm } from "@/components/inventory-adjustment-form";
import { InventoryCountForm } from "@/components/inventory-count-form";
import { InventoryDamageForm } from "@/components/inventory-damage-form";
import { InventoryReorderPointForm } from "@/components/inventory-reorder-point-form";
import { InventoryTransferForm } from "@/components/inventory-transfer-form";
import { InventoryShipmentSettlementForm } from "@/components/inventory-shipment-settlement-form";
import { MovementTypeFilter } from "@/components/movement-type-filter";
import { StockRequestDecisionForm, StockRequestForm } from "@/components/stock-approval-forms";
import { WorkspaceShell } from "@/components/workspace-shell";
import { canManageCatalog, canManagePricing, canManageSuppliers } from "@/lib/permissions";
import { getPageCount, parsePage } from "@/lib/pagination";
import { quantityToReachReorderPoint } from "@/lib/inventory";
import { formatPackageDisplay } from "@/lib/packaging";
import { prisma } from "@/lib/prisma";
import { getWorkspace } from "@/lib/workspace";

const pageSize = 25;
const movementPageSize = 20;

export default async function InventoryPage({
  searchParams,
}: {
  searchParams: Promise<{ q?: string; status?: string; page?: string; movementQ?: string; movementType?: string; movementPage?: string; shipmentPage?: string; approvalPage?: string }>;
}) {
  const { session, membership, organization, store } = await getWorkspace({ allowWarehouseStaff: true, feature: "inventory", operation: "view" });
  const { q = "", status: rawStatus, page: rawPage, movementQ = "", movementType: rawMovementType, movementPage: rawMovementPage, shipmentPage: rawShipmentPage, approvalPage: rawApprovalPage } = await searchParams;
  const canAdjust = canManageCatalog(membership.role);
  const canRequest = membership.role === MembershipRole.WAREHOUSE_STAFF && store.type === "WAREHOUSE";
  const canRequestDamage = membership.role === MembershipRole.INVENTORY_MANAGER;
  const canReview = canManagePricing(membership.role) || (canAdjust && store.type === "WAREHOUSE");
  const canTransfer = canAdjust || (membership.role === MembershipRole.WAREHOUSE_STAFF && store.type === "WAREHOUSE");
  const canCreatePurchaseOrder = canManageSuppliers(membership.role);
  const query = q.trim().slice(0, 80);
  const status = rawStatus === "low" || rawStatus === "out" ? rawStatus : "all";
  const movementQuery = movementQ.trim().slice(0, 80);
  const movementType = Object.values(InventoryMovementType).find((type) => type === rawMovementType);
  const where: Prisma.InventoryLevelWhereInput = {
    organizationId: organization.id,
    storeId: store.id,
    ...(status === "out" ? { quantity: { lte: 0 } } : {}),
    variant: {
      ...(query
        ? {
            OR: [
              { name: { contains: query, mode: "insensitive" } },
              { sku: { contains: query, mode: "insensitive" } },
              { barcode: { contains: query, mode: "insensitive" } },
              { product: { name: { contains: query, mode: "insensitive" } } },
              { product: { category: { is: { name: { contains: query, mode: "insensitive" } } } } },
            ],
          }
        : {}),
      product: { archivedAt: null },
    },
  };
  if (status === "low") {
    const searchPattern = `%${query}%`;
    const matchingRows = await prisma.$queryRaw<{ id: string }[]>(Prisma.sql`
      SELECT level."id"
      FROM "InventoryLevel" AS level
      INNER JOIN "ProductVariant" AS variant ON variant."id" = level."variantId"
      INNER JOIN "Item" AS product ON product."id" = variant."productId"
      LEFT JOIN "Category" AS category ON category."id" = product."categoryId"
      WHERE level."organizationId" = ${organization.id}
        AND level."storeId" = ${store.id}
        AND product."archivedAt" IS NULL
        AND level."quantity" > 0
        AND level."quantity" <= level."reorderPoint"
        AND (
          ${query} = ''
          OR variant."name" ILIKE ${searchPattern}
          OR variant."sku" ILIKE ${searchPattern}
          OR variant."barcode" ILIKE ${searchPattern}
          OR product."name" ILIKE ${searchPattern}
          OR category."name" ILIKE ${searchPattern}
        )
    `);
    where.id = { in: matchingRows.map(({ id }) => id) };
  }

  const movementWhere: Prisma.InventoryMovementWhereInput = {
    organizationId: organization.id,
    storeId: store.id,
    ...(movementType ? { type: movementType } : {}),
    ...(movementQuery ? {
      OR: [
        { reason: { contains: movementQuery, mode: "insensitive" as const } },
        { variant: { sku: { contains: movementQuery, mode: "insensitive" as const } } },
        { variant: { product: { name: { contains: movementQuery, mode: "insensitive" as const } } } },
      ],
    } : {}),
  };
  const [levelCount, summaryRows, movementCount, receiptCount] = await Promise.all([
    prisma.inventoryLevel.count({ where }),
    prisma.$queryRaw<{ tracked: bigint; totalUnits: bigint; lowStockCount: bigint; outOfStockCount: bigint }[]>`
      SELECT
        COUNT(*)::bigint AS tracked,
        COALESCE(SUM("quantity"), 0)::bigint AS "totalUnits",
        COUNT(*) FILTER (WHERE "quantity" <= "reorderPoint")::bigint AS "lowStockCount",
        COUNT(*) FILTER (WHERE "quantity" <= 0)::bigint AS "outOfStockCount"
      FROM "InventoryLevel" AS level
      INNER JOIN "ProductVariant" AS variant ON variant."id" = level."variantId"
      INNER JOIN "Item" AS product ON product."id" = variant."productId"
      WHERE level."organizationId" = ${organization.id}
        AND level."storeId" = ${store.id}
        AND product."archivedAt" IS NULL
    `,
    prisma.inventoryMovement.count({ where: movementWhere }),
    prisma.inventoryMovement.count({
      where: { organizationId: organization.id, storeId: store.id, type: InventoryMovementType.RECEIPT },
    }),
  ]);
  const [transferStores, transfers, recentShipments] = await Promise.all([
    prisma.store.findMany({
      where: { organizationId: organization.id, active: true, id: { not: store.id } },
      select: { id: true, name: true },
      orderBy: { name: "asc" },
    }),
    prisma.stockTransfer.findMany({
      where: { organizationId: organization.id, OR: [{ fromStoreId: store.id }, { toStoreId: store.id }] },
      include: {
        variant: { include: { product: { select: { name: true } } } },
        fromStore: { select: { name: true } },
        toStore: { select: { name: true } },
        createdBy: { select: { name: true, email: true } },
      },
      orderBy: [{ createdAt: "desc" }, { id: "desc" }],
      take: 20,
    }),
    canTransfer
      ? prisma.stockShipment.findMany({
        where: { organizationId: organization.id, OR: [{ fromStoreId: store.id }, { toStoreId: store.id }] },
        include: {
          fromStore: { select: { name: true } },
          toStore: { select: { name: true } },
          items: { include: { variant: { include: { product: { select: { name: true } } } } } },
        },
        orderBy: [{ createdAt: "desc" }, { id: "desc" }],
        take: 20,
      })
      : Promise.resolve([]),
  ]);
  const shipmentWhere = Prisma.sql`
    shipment."organizationId" = ${organization.id}
    AND (shipment."fromStoreId" = ${store.id} OR shipment."toStoreId" = ${store.id})
    AND EXISTS (
      SELECT 1 FROM "StockShipmentItem" item
      WHERE item."shipmentId" = shipment."id"
        AND item."receivedQuantity"::bigint + item."lostQuantity"::bigint < item."quantity"
    )
  `;
  const shipmentCounts = canTransfer
    ? await prisma.$queryRaw<{ count: bigint }[]>(Prisma.sql`SELECT COUNT(*)::bigint AS count FROM "StockShipment" shipment WHERE ${shipmentWhere}`)
    : [];
  const shipmentCount = Number(shipmentCounts[0]?.count ?? 0n);
  const shipmentPageCount = getPageCount(shipmentCount, 20);
  const shipmentPage = Math.min(parsePage(rawShipmentPage), shipmentPageCount);
  const shipmentIds = canTransfer
    ? await prisma.$queryRaw<{ id: string }[]>(Prisma.sql`
      SELECT shipment."id" FROM "StockShipment" shipment
      WHERE ${shipmentWhere}
      ORDER BY shipment."createdAt" DESC, shipment."id" DESC
      LIMIT 20 OFFSET ${(shipmentPage - 1) * 20}
    `)
    : [];
  const shipments = shipmentIds.length
    ? await prisma.stockShipment.findMany({
      where: { organizationId: organization.id, id: { in: shipmentIds.map(({ id }) => id) } },
      include: {
        fromStore: { select: { name: true } },
        toStore: { select: { name: true } },
        items: { include: { variant: { include: { product: { select: { name: true } } } } } },
      },
      orderBy: [{ createdAt: "desc" }, { id: "desc" }],
    })
    : [];
  const pageCount = getPageCount(levelCount, pageSize);
  const page = Math.min(parsePage(rawPage), pageCount);
  const movementPageCount = getPageCount(movementCount, movementPageSize);
  const movementPage = Math.min(parsePage(rawMovementPage), movementPageCount);
  const recentMovements = await prisma.inventoryMovement.findMany({
    where: movementWhere,
    include: {
      store: { select: { name: true } },
      variant: { include: { product: true, inventoryLevels: { where: { storeId: store.id }, select: { quantity: true } } } },
      createdBy: { select: { name: true, email: true } },
    },
    orderBy: [{ createdAt: "desc" }, { id: "desc" }],
    skip: (movementPage - 1) * movementPageSize,
    take: movementPageSize,
  });
  const levels = await prisma.inventoryLevel.findMany({
    where,
    include: {
      variant: { include: { product: true } },
    },
    orderBy: [{ quantity: "asc" }, { updatedAt: "desc" }, { id: "asc" }],
    skip: (page - 1) * pageSize,
    take: pageSize,
  });
  const approvalWhere: Prisma.StockApprovalRequestWhereInput = {
    organizationId: organization.id, storeId: store.id,
    ...(canReview ? { OR: [
      { status: "PENDING", ...(canManagePricing(membership.role) ? {} : { type: { not: "DAMAGE" as const } }) },
      ...(canRequestDamage ? [{ requestedById: membership.userId, type: "DAMAGE" as const }] : []),
    ] } : { requestedById: membership.userId }),
  };
  const approvalCount = canReview || canRequest || canRequestDamage ? await prisma.stockApprovalRequest.count({ where: approvalWhere }) : 0;
  const approvalPageCount = getPageCount(approvalCount, 20);
  const approvalPage = Math.min(parsePage(rawApprovalPage), approvalPageCount);
  const approvalRequests = canReview || canRequest || canRequestDamage ? await prisma.stockApprovalRequest.findMany({
    where: approvalWhere,
    include: { variant: { include: { product: { select: { name: true } } } }, requestedBy: { select: { name: true, email: true } } },
    orderBy: [{ createdAt: "desc" }, { id: "desc" }],
    skip: (approvalPage - 1) * 20,
    take: 20,
  }) : [];
  // The transfer form lists only the variants on this page so the payload stays bounded for large catalogs.
  const availableTransferVariants = levels.map((level) => ({
    id: level.variantId,
    name: level.variant.name,
    sku: level.variant.sku,
    productName: level.variant.product.name,
    available: level.quantity - level.reserved,
  }));
  const summary = summaryRows[0];
  const movementClearParams = new URLSearchParams();
  if (query) movementClearParams.set("q", query);
  if (status !== "all") movementClearParams.set("status", status);
  if (page > 1) movementClearParams.set("page", String(page));
  const movementClearHref = movementClearParams.size
    ? `/inventory?${movementClearParams.toString()}`
    : "/inventory";
  const exportParams = new URLSearchParams();
  if (query) exportParams.set("q", query);
  if (status !== "all") exportParams.set("status", status);
  const exportHref = `/inventory/export${exportParams.size ? `?${exportParams.toString()}` : ""}`;
  const pageHref = (target: number) => {
    const params = new URLSearchParams();
    if (query) params.set("q", query);
    if (status !== "all") params.set("status", status);
    params.set("page", String(target));
    if (movementQuery) params.set("movementQ", movementQuery);
    if (movementType) params.set("movementType", movementType);
    if (movementPage > 1) params.set("movementPage", String(movementPage));
    return `/inventory?${params.toString()}`;
  };
  const movementHref = (target: number) => {
    const params = new URLSearchParams();
    if (query) params.set("q", query);
    if (status !== "all") params.set("status", status);
    if (page > 1) params.set("page", String(page));
    if (movementQuery) params.set("movementQ", movementQuery);
    if (movementType) params.set("movementType", movementType);
    if (target > 1) params.set("movementPage", String(target));
    return `/inventory?${params.toString()}`;
  };
  const shipmentHref = (target: number) => {
    const params = new URLSearchParams();
    if (query) params.set("q", query);
    if (status !== "all") params.set("status", status);
    if (page > 1) params.set("page", String(page));
    if (movementQuery) params.set("movementQ", movementQuery);
    if (movementType) params.set("movementType", movementType);
    if (movementPage > 1) params.set("movementPage", String(movementPage));
    if (target > 1) params.set("shipmentPage", String(target));
    return `/inventory${params.size ? `?${params.toString()}` : ""}`;
  };
  const approvalHref = (target: number) => {
    const params = new URLSearchParams();
    if (query) params.set("q", query);
    if (status !== "all") params.set("status", status);
    if (page > 1) params.set("page", String(page));
    if (movementQuery) params.set("movementQ", movementQuery);
    if (movementType) params.set("movementType", movementType);
    if (movementPage > 1) params.set("movementPage", String(movementPage));
    if (shipmentPage > 1) params.set("shipmentPage", String(shipmentPage));
    if (target > 1) params.set("approvalPage", String(target));
    return `/inventory${params.size ? `?${params.toString()}` : ""}#stock-requests`;
  };
  const rangeStart = levelCount === 0 ? 0 : (page - 1) * pageSize + 1;
  const rangeEnd = Math.min(page * pageSize, levelCount);
  const movementRangeStart = movementCount === 0 ? 0 : (movementPage - 1) * movementPageSize + 1;
  const movementRangeEnd = Math.min(movementPage * movementPageSize, movementCount);

  return (
    <WorkspaceShell
      activeSection="inventory"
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
          <p className="breadcrumbs">{membership.role === MembershipRole.WAREHOUSE_STAFF ? "Warehouse" : <Link href="/dashboard">Workspace</Link>} / Inventory</p>
          <h1>Inventory control</h1>
          <p className="header-note">Stock levels and traceable adjustments for {store.name}.</p>
        </div>
        <div className="header-store">{Number(summary?.totalUnits ?? 0n).toLocaleString("en-GH")} units<span>Current on-hand total</span></div>
      </header>

      <div className="section-heading">
        <div><p className="eyebrow">Stock health</p><h2>Store inventory</h2></div>
        <span className="data-source-note">Live stock ledger · {levelCount.toLocaleString("en-GH")} variants</span>
      </div>

      <section className="inventory-summary" aria-label="Inventory summary">
        <article className="inventory-summary-card"><span>Tracked variants</span><strong>{Number(summary?.tracked ?? 0n).toLocaleString("en-GH")}</strong></article>
        <article className="inventory-summary-card"><span>At or below reorder point</span><strong className={Number(summary?.lowStockCount ?? 0n) ? "stock-low" : ""}>{Number(summary?.lowStockCount ?? 0n).toLocaleString("en-GH")}</strong></article>
        <article className="inventory-summary-card"><span>Out of stock</span><strong className={Number(summary?.outOfStockCount ?? 0n) ? "stock-low" : ""}>{Number(summary?.outOfStockCount ?? 0n).toLocaleString("en-GH")}</strong></article>
        <article className="inventory-summary-card"><span>Receipts recorded</span><strong>{receiptCount.toLocaleString("en-GH")}</strong></article>
      </section>

      <section className="data-panel inventory-table-panel">
        <div className="panel-title-row">
          <div><h2>Stock by item</h2><p>Quantity changes are recorded with an audit trail.</p></div>
          <div className="inventory-table-actions">
            {membership.role !== MembershipRole.WAREHOUSE_STAFF && <a className="report-export-link" href={exportHref}>Export CSV</a>}
            <span className="table-count">{rangeStart}–{rangeEnd} of {levelCount.toLocaleString("en-GH")}</span>
          </div>
        </div>
        <form className="search-form inventory-search-form" method="get" role="search">
          <label className="visually-hidden" htmlFor="inventory-search">Search items by name, SKU, barcode, or category</label>
          <input id="inventory-search" name="q" type="search" defaultValue={query} placeholder="Search item, SKU, barcode, or category..." maxLength={80} />
          <label className="visually-hidden" htmlFor="inventory-status">Filter by stock status</label>
          <select id="inventory-status" name="status" defaultValue={status}>
            <option value="all">All stock</option>
            <option value="low">Low stock</option>
            <option value="out">Out of stock</option>
          </select>
          {movementQuery && <input type="hidden" name="movementQ" value={movementQuery} />}
          {movementPage > 1 && <input type="hidden" name="movementPage" value={movementPage} />}
          <button className="button-quiet" type="submit">Apply</button>
          {(query || status !== "all") && <Link className="clear-search" href={movementQuery ? `/inventory?${new URLSearchParams({ movementQ: movementQuery, ...(movementPage > 1 ? { movementPage: String(movementPage) } : {}) }).toString()}` : "/inventory"}>Clear</Link>}
        </form>
        <div className="table-scroll">
          <table className="data-table operational-table">
            <thead><tr><th>Item</th><th>SKU</th><th>On hand</th><th>Reserved</th><th>Available</th><th>Reorder point</th><th>To reorder point</th><th>Updated</th>{(canAdjust || canRequest) && <th>Stock actions</th>}</tr></thead>
            <tbody>
              {levels.map((level) => {
                const lowStock = level.quantity <= level.reorderPoint;
                const packaging = {
                  baseUnitName: level.variant.baseUnitName,
                  packageUnitName: level.variant.packageUnitName,
                  unitsPerPackage: level.variant.unitsPerPackage,
                  sellMode: level.variant.sellMode,
                };
                const available = Math.max(0, level.quantity - level.reserved);
                return (
                  <tr key={level.id}>
                    <td><strong>{level.variant.product.name}</strong><small className="table-secondary">{level.variant.name}</small></td>
                    <td>{level.variant.sku}</td>
                    <td><span className={`stock-value${lowStock ? " stock-low" : ""}`}>{formatPackageDisplay(packaging, level.quantity)}</span></td>
                    <td>{formatPackageDisplay(packaging, level.reserved)}</td>
                    <td>{formatPackageDisplay(packaging, available)}</td>
                    <td>{canAdjust
                      ? <InventoryReorderPointForm key={`${level.id}-${level.reorderPoint}`} variantId={level.variantId} reorderPoint={level.reorderPoint} />
                      : formatPackageDisplay(packaging, level.reorderPoint)}</td>
                    <td>{formatPackageDisplay(packaging, quantityToReachReorderPoint(available, level.reorderPoint))}</td>
                    <td>{new Intl.DateTimeFormat("en-GH", { dateStyle: "medium", timeZone: organization.timezone }).format(level.updatedAt)}</td>
                    {canAdjust && <td>
                      <InventoryAdjustmentForm key={level.id} variantId={level.variantId} />
                      <InventoryCountForm variantId={level.variantId} quantity={level.quantity} />
                      {canManagePricing(membership.role) ? <InventoryDamageForm variantId={level.variantId} available={Math.max(0, level.quantity - level.reserved)} /> : <StockRequestForm type="damage" variantId={level.variantId} storeId={store.id} requestKey={randomUUID()} quantity={level.quantity} available={Math.max(0, level.quantity - level.reserved)} stockRevision={level.stockRevision.toString()} inventoryLevelId={level.id} />}
                      {canCreatePurchaseOrder && quantityToReachReorderPoint(Math.max(0, level.quantity - level.reserved), level.reorderPoint) > 0 && (
                        <Link
                          className="inventory-order-link"
                          href={`/purchasing?restockVariant=${encodeURIComponent(level.variantId)}&restockQuantity=${quantityToReachReorderPoint(Math.max(0, level.quantity - level.reserved), level.reorderPoint)}`}
                        >
                          Order {quantityToReachReorderPoint(Math.max(0, level.quantity - level.reserved), level.reorderPoint)}
                        </Link>
                      )}
                    </td>}
                    {canRequest && <td>
                      {(["adjustment", "count", "damage"] as const).map((type) => <StockRequestForm
                        key={`${level.id}-${type}`} type={type} variantId={level.variantId} storeId={store.id}
                        requestKey={randomUUID()} quantity={level.quantity} available={Math.max(0, level.quantity - level.reserved)}
                        stockRevision={level.stockRevision.toString()} inventoryLevelId={level.id}
                      />)}
                    </td>}
                  </tr>
                );
              })}
              {levels.length === 0 && <tr><td className="table-empty" colSpan={canAdjust || canRequest ? 9 : 8}>{query || status !== "all"
                ? `No stock items match the selected search and status${query ? ` for “${query}”` : ""}.`
                : membership.role === MembershipRole.WAREHOUSE_STAFF
                  ? "No inventory tracked at this warehouse yet."
                  : <>No inventory tracked yet. <Link href="/products">Add your first item</Link> to create its stock record.</>}</td></tr>}
            </tbody>
          </table>
        </div>
        {levelCount > 0 && (
          <nav className="customer-directory-pagination inventory-pagination" aria-label="Inventory pages">
            <span>Showing {rangeStart}–{rangeEnd} of {levelCount.toLocaleString("en-GH")}{query ? ` matching “${query}”` : ""}{status !== "all" ? ` · ${status === "low" ? "low stock" : "out of stock"}` : ""}</span>
            <div>
              {page > 1 ? <Link className="button-quiet" href={pageHref(page - 1)}>Previous</Link> : <span className="button-quiet pagination-disabled">Previous</span>}
              <span>Page {page} of {pageCount}</span>
              {page < pageCount ? <Link className="button-quiet" href={pageHref(page + 1)}>Next</Link> : <span className="button-quiet pagination-disabled">Next</span>}
            </div>
          </nav>
        )}
      </section>

      {(canReview || canRequest || canRequestDamage) && <section className="data-panel movement-panel" id="stock-requests">
        <div className="panel-title-row"><div>
          <h2>{canReview ? "Pending stock requests" : "My stock requests"}</h2>
          <p>{canReview ? "Review stock requests before stock changes. Reject stale counts so they can be recounted." : "Requests do not change stock until an authorized reviewer approves them."}</p>
        </div><span className="table-count">{approvalCount.toLocaleString("en-GH")} requests</span></div>
        <div className="movement-list">
          {approvalRequests.map((request) => <article className="movement-item" key={request.id}>
            <div>
              <strong>{request.variant.product.name} · {request.variant.sku}</strong>
              <span>{request.type === "COUNT" ? `Count ${request.quantity} (was ${request.expectedQuantity})` : request.type === "DAMAGE" ? `Damage ${request.quantity}` : `Adjustment ${request.quantity > 0 ? "+" : ""}${request.quantity}`} · {request.status.toLowerCase()}</span>
              <span>{request.reason} · {request.requestedBy?.name ?? request.requestedBy?.email ?? "Former user"}</span>
              <small>{new Intl.DateTimeFormat("en-GH", { dateStyle: "medium", timeStyle: "short", timeZone: organization.timezone }).format(request.createdAt)}</small>
              {canReview && request.status === "PENDING" && request.requestedById !== membership.userId && (request.type !== "DAMAGE" || canManagePricing(membership.role)) && <StockRequestDecisionForm requestId={request.id} storeId={store.id} />}
            </div>
          </article>)}
          {approvalRequests.length === 0 && <p className="movement-empty">{canReview ? "No pending stock requests at this location." : "Your stock requests will appear here."}</p>}
        </div>
        {approvalPageCount > 1 && <nav className="customer-directory-pagination" aria-label="Stock request pages">
          {approvalPage > 1 && <Link className="button-quiet" href={approvalHref(approvalPage - 1)}>Previous</Link>}
          <span>Page {approvalPage} of {approvalPageCount}</span>
          {approvalPage < approvalPageCount && <Link className="button-quiet" href={approvalHref(approvalPage + 1)}>Next</Link>}
        </nav>}
      </section>}

      <section className="data-panel movement-panel" id="stock-movement-history">
        <div className="panel-title-row"><div><h2>Stock movement history</h2><p>Auditable receipts and adjustments across this store.</p></div><span className="table-count">{movementCount.toLocaleString("en-GH")} movements</span></div>
        <form className="search-form movement-filter-form" method="get" role="search">
          <MovementTypeFilter value={movementType} types={Object.values(InventoryMovementType)} />
          <label className="visually-hidden" htmlFor="movement-search">Search movements by item, SKU, exact movement type, or reason</label>
          <input id="movement-search" name="movementQ" type="search" defaultValue={movementQuery} placeholder="All items" maxLength={80} />
          <span className="movement-location-filter">Location: <strong>{store.name}</strong></span>
          {query && <input type="hidden" name="q" value={query} />}
          {status !== "all" && <input type="hidden" name="status" value={status} />}
          {page > 1 && <input type="hidden" name="page" value={page} />}
          <button className="button-quiet" type="submit">Search</button>
          {(movementQuery || movementType) && <Link className="clear-search" href={movementClearHref}>Clear</Link>}
        </form>
        <div className="table-scroll movement-table-scroll">
          <table className="data-table movement-table">
            <thead><tr><th>Date</th><th>Item</th><th>Type</th><th>Location</th><th>Reference</th><th>In</th><th>Out</th><th>Balance</th><th>Value</th><th>By</th></tr></thead>
            <tbody>
          {recentMovements.map((movement) => {
            const balance = movement.variant.inventoryLevels[0]?.quantity ?? 0;
            const value = Math.abs(movement.quantityDelta) * Number(movement.variant.costPrice ?? 0);
            return <tr key={movement.id}>
              <td>{new Intl.DateTimeFormat("en-GH", { dateStyle: "medium", timeZone: organization.timezone }).format(movement.createdAt)}</td>
              <td><strong>{movement.variant.product.name}</strong><small className="table-secondary">{movement.variant.sku}</small></td>
              <td><span className="movement-type-badge">{movement.type.replaceAll("_", " ")}</span></td>
              <td>{movement.store.name}</td>
              <td>{movement.reference ?? movement.reason ?? "—"}</td>
              <td className="movement-in">{movement.quantityDelta > 0 ? `+${movement.quantityDelta}` : "—"}</td>
              <td className="movement-out">{movement.quantityDelta < 0 ? movement.quantityDelta : "—"}</td>
              <td>{balance.toLocaleString("en-GH")}</td>
              <td>{value > 0 ? `GHS ${value.toLocaleString("en-GH", { minimumFractionDigits: 2 })}` : "—"}</td>
              <td>{movement.createdBy?.name ?? movement.createdBy?.email ?? "System"}</td>
            </tr>;
          })}
            </tbody>
          </table>
          {recentMovements.length === 0 && <p className="movement-empty">{movementQuery ? `No stock movements match “${movementQuery}”.` : "Stock receipts and adjustments will appear here as they are recorded."}</p>}
        </div>
        {movementCount > 0 && (
          <nav className="customer-directory-pagination inventory-pagination" aria-label="Stock movement pages">
            <span>Showing {movementRangeStart}–{movementRangeEnd} of {movementCount.toLocaleString("en-GH")}{movementQuery ? ` matching “${movementQuery}”` : ""}</span>
            <div>
              {movementPage > 1 ? <Link className="button-quiet" href={movementHref(movementPage - 1)}>Previous</Link> : <span className="button-quiet pagination-disabled">Previous</span>}
              <span>Page {movementPage} of {movementPageCount}</span>
              {movementPage < movementPageCount ? <Link className="button-quiet" href={movementHref(movementPage + 1)}>Next</Link> : <span className="button-quiet pagination-disabled">Next</span>}
            </div>
          </nav>
        )}
      </section>
      {canTransfer && (
        <section className="data-panel transfer-panel">
          <div className="panel-title-row">
            <div><h2>Transfers between locations</h2><p>Dispatched stock remains in transit until the destination confirms receipt or a manager records a loss.</p></div>
            <span className="table-count">{store.name} · source</span>
          </div>
          <div className="transfer-content">
            {transferStores.length > 0
              ? <InventoryTransferForm variants={availableTransferVariants} stores={transferStores} requestKey={randomUUID()} storeId={store.id} />
              : <p className="permission-note">Add another active location to enable stock transfers.</p>}
            <div className="transfer-history">
              <h3>In-transit transfers</h3>
              {shipments.map((shipment) => (
                <article className="transfer-history-item" key={shipment.id}>
                  <strong>{shipment.fromStore.name} → {shipment.toStore.name}</strong>
                  <small>{shipment.reason} · {new Intl.DateTimeFormat("en-GH", { dateStyle: "medium", timeStyle: "short", timeZone: organization.timezone }).format(shipment.createdAt)}</small>
                  {shipment.items.map((item) => {
                    const remaining = item.quantity - item.receivedQuantity - item.lostQuantity;
                    return (
                      <div key={item.id}>
                        <strong>{item.variant.product.name} · {item.variant.name} · {item.variant.sku}</strong>
                        <span>{item.quantity} sent · {item.receivedQuantity} received · {item.lostQuantity} lost · {remaining} in transit</span>
                        {remaining > 0 && shipment.toStoreId === store.id && <InventoryShipmentSettlementForm shipmentId={shipment.id} itemId={item.id} remaining={remaining} operation="receive" requestKey={randomUUID()} storeId={store.id} />}
                        {remaining > 0 && canAdjust && <InventoryShipmentSettlementForm shipmentId={shipment.id} itemId={item.id} remaining={remaining} operation="loss" requestKey={randomUUID()} storeId={store.id} />}
                      </div>
                    );
                  })}
                </article>
              ))}
              {shipments.length === 0 && <p className="movement-empty">No transfers are in transit at this location.</p>}
              {shipmentPageCount > 1 && <nav className="customer-directory-pagination" aria-label="In-transit transfer pages">
                {shipmentPage > 1 && <Link className="button-quiet" href={shipmentHref(shipmentPage - 1)}>Previous</Link>}
                <span>Page {shipmentPage} of {shipmentPageCount}</span>
                {shipmentPage < shipmentPageCount && <Link className="button-quiet" href={shipmentHref(shipmentPage + 1)}>Next</Link>}
              </nav>}
              <h3>Recent transfer history</h3>
              {recentShipments.map((shipment) => (
                <article className="transfer-history-item" key={shipment.id}>
                  <strong>{shipment.fromStore.name} → {shipment.toStore.name}</strong>
                  {shipment.items.map((item) => <span key={item.id}>
                    {item.variant.product.name} · {item.variant.sku}: {item.quantity} sent, {item.receivedQuantity} received, {item.lostQuantity} lost, {item.quantity - item.receivedQuantity - item.lostQuantity} in transit
                  </span>)}
                  <small>{shipment.reason} · {new Intl.DateTimeFormat("en-GH", { dateStyle: "medium", timeStyle: "short", timeZone: organization.timezone }).format(shipment.createdAt)}</small>
                </article>
              ))}
              <h3>Previously completed transfers</h3>
              {transfers.length > 0 ? transfers.map((transfer) => (
                <article className="transfer-history-item" key={transfer.id}>
                  <strong>{transfer.variant.product.name} · {transfer.variant.name}</strong>
                  <span>{transfer.quantity} units · {transfer.fromStore.name} → {transfer.toStore.name}</span>
                  <small>{transfer.reason ?? ""}{transfer.createdBy ? ` · ${transfer.createdBy.name ?? transfer.createdBy.email}` : ""} · {new Intl.DateTimeFormat("en-GH", { dateStyle: "medium", timeStyle: "short", timeZone: organization.timezone }).format(transfer.createdAt)}</small>
                </article>
              )) : <p className="movement-empty">Completed store transfers will appear here.</p>}
            </div>
          </div>
        </section>
      )}
      <footer className="workspace-footer"><span>{organization.name}</span><span>{store.name} · {organization.currency}</span></footer>
    </WorkspaceShell>
  );
}
