import { MembershipRole, ProductApprovalRequestStatus, ProductApprovalRequestType } from "@prisma/client";
import Link from "next/link";

import { ProductApprovalRequestForm } from "@/components/product-approval-request-form";
import { StockApprovalRequestForm } from "@/components/stock-approval-request-form";
import { ApprovalRequestPanel } from "@/components/approval-request-panel";
import { ApprovalRequestStatusBadge } from "@/components/approval-request-status-badge";
import { WorkspaceShell } from "@/components/workspace-shell";
import { getPageCount, parsePage } from "@/lib/pagination";
import { prisma } from "@/lib/prisma";
import { getWorkspace } from "@/lib/workspace";

const pageSize = 20;

export default async function ProductApprovalsPage({
  searchParams,
}: {
  searchParams: Promise<{ status?: string; type?: string; page?: string; q?: string }>;
}) {
  const { session, membership, organization, store } = await getWorkspace({
    feature: "inventory",
    operation: "view",
  });

  const { status: rawStatus, type: rawType, page: rawPage } = await searchParams;

  const isSalesPerson = membership.role === MembershipRole.SALES_PERSON;
  const isApprover =
    membership.role === MembershipRole.OWNER || membership.role === MembershipRole.MANAGER;

  const statusFilter =
    rawStatus === "pending" || rawStatus === "approved" || rawStatus === "rejected"
      ? rawStatus
      : "all";
  const typeFilter =
    rawType === "product" || rawType === "stock" ? rawType : "all";

  // Build where clause
  // eslint-disable-next-line @typescript-eslint/no-explicit-any
  const where: any = {
    organizationId: organization.id,
    ...(statusFilter !== "all" && {
      status: statusFilter.toUpperCase() as ProductApprovalRequestStatus,
    }),
    ...(typeFilter !== "all" && {
      type: (typeFilter === "product" ? "ADD_PRODUCT" : "ADD_STOCK") as ProductApprovalRequestType,
    }),
  };

  // For non-approvers, only show their own requests
  if (!isApprover) {
    where.requestedById = membership.userId;
  }

  const [totalCount, requests] = await Promise.all([
    prisma.productApprovalRequest.count({ where }),
    prisma.productApprovalRequest.findMany({
      where,
      include: {
        requestedBy: { select: { name: true, email: true } },
        decidedBy: { select: { name: true, email: true } },
      },
      orderBy: { createdAt: "desc" },
      skip: (parsePage(rawPage) - 1) * pageSize,
      take: pageSize,
    }),
  ]);

  const pageCount = getPageCount(totalCount, pageSize);
  const page = Math.min(parsePage(rawPage), pageCount);

  const buildFilterUrl = (key: string, value: string) => {
    const params = new URLSearchParams();
    if (statusFilter !== "all" && key !== "status") params.set("status", statusFilter);
    if (typeFilter !== "all" && key !== "type") params.set("type", typeFilter);
    if (key !== "page") params.set("page", "1");
    if (value !== "all") params.set(key, value);
    return `/products/requests?${params.toString()}`;
  };

  return (
    <WorkspaceShell
      activeSection="products"
      membershipId={membership.id}
      organizationId={organization.id}
      organizationName={organization.name}
      storeId={store.id}
      storeName={store.name}
      currency={organization.currency}
      userName={session.user.name || session.user.email || "User"}
      role={membership.role}
    >
      <div className="page-container">
        <div className="page-header">
          <h1>Product & Stock Approvals</h1>
          <div className="page-meta">
            <span className="meta-item">Total: {totalCount}</span>
            <span className="meta-item">Page: {page} of {pageCount}</span>
          </div>
        </div>

        {/* Request Submission Forms - Only for Sales Person */}
        {isSalesPerson && (
          <section className="approval-forms-section">
            <h2>Submit Request</h2>
            <div className="forms-grid">
              <ProductApprovalRequestForm />
              <StockApprovalRequestForm />
            </div>
          </section>
        )}

        {/* Filter Controls */}
        <div className="filter-controls">
          <div className="filter-group">
            <label>Status:</label>
            <div className="button-group">
              <Link
                href={buildFilterUrl("status", "all")}
                className={`filter-button ${statusFilter === "all" ? "active" : ""}`}
              >
                All
              </Link>
              <Link
                href={buildFilterUrl("status", "pending")}
                className={`filter-button ${statusFilter === "pending" ? "active" : ""}`}
              >
                Pending
              </Link>
              <Link
                href={buildFilterUrl("status", "approved")}
                className={`filter-button ${statusFilter === "approved" ? "active" : ""}`}
              >
                Approved
              </Link>
              <Link
                href={buildFilterUrl("status", "rejected")}
                className={`filter-button ${statusFilter === "rejected" ? "active" : ""}`}
              >
                Rejected
              </Link>
            </div>
          </div>

          <div className="filter-group">
            <label>Type:</label>
            <div className="button-group">
              <Link
                href={buildFilterUrl("type", "all")}
                className={`filter-button ${typeFilter === "all" ? "active" : ""}`}
              >
                All
              </Link>
              <Link
                href={buildFilterUrl("type", "product")}
                className={`filter-button ${typeFilter === "product" ? "active" : ""}`}
              >
                Add Product
              </Link>
              <Link
                href={buildFilterUrl("type", "stock")}
                className={`filter-button ${typeFilter === "stock" ? "active" : ""}`}
              >
                Add Stock
              </Link>
            </div>
          </div>
        </div>

        {/* Requests List */}
        <div className="requests-list">
          {requests.length === 0 ? (
            <div className="empty-state">
              <p>No requests found</p>
              {!isApprover && (
                <p className="text-muted">Submit your first request above to get started</p>
              )}
            </div>
          ) : (
            <div className="requests-table">
              <div className="table-header">
                <div className="col-type">Type</div>
                <div className="col-details">Details</div>
                <div className="col-requester">Requested By</div>
                <div className="col-status">Status</div>
                <div className="col-date">Date</div>
                {isApprover && <div className="col-action">Action</div>}
              </div>
              {requests.map((request) => (
                <div key={request.id} className="table-row">
                  <div className="col-type">
                    <span className="type-badge">
                      {request.type === ProductApprovalRequestType.ADD_PRODUCT
                        ? "Add Product"
                        : "Add Stock"}
                    </span>
                  </div>
                  <div className="col-details">
                    <div className="detail-info">
                      {request.type === ProductApprovalRequestType.ADD_PRODUCT ? (
                        <>
                          <div className="detail-name">{request.productName}</div>
                          <div className="detail-sku">SKU: {request.productSku}</div>
                        </>
                      ) : (
                        <>
                          <div className="detail-name">
                            Variant {request.variantId}
                          </div>
                          <div className="detail-sku">
                            Qty: {request.quantity?.toString()} | SKU: {request.productSku || 'N/A'}
                          </div>
                        </>
                      )}
                      {request.reason && (
                        <div className="detail-reason">{request.reason}</div>
                      )}
                    </div>
                  </div>
                  <div className="col-requester">
                    <div className="requester-name">
                      {request.requestedBy?.name || "Unknown"}
                    </div>
                    <div className="requester-email">
                      {request.requestedBy?.email}
                    </div>
                  </div>
                  <div className="col-status">
                    <ApprovalRequestStatusBadge status={request.status} />
                  </div>
                  <div className="col-date">
                    <div className="date-submitted">
                      {request.createdAt.toLocaleDateString()}
                    </div>
                    <div className="date-time">
                      {request.createdAt.toLocaleTimeString([], {
                        hour: "2-digit",
                        minute: "2-digit",
                      })}
                    </div>
                  </div>
                  {isApprover && request.status === ProductApprovalRequestStatus.PENDING && (
                    <div className="col-action">
                      <ApprovalRequestPanel requestId={request.id} />
                    </div>
                  )}
                </div>
              ))}
            </div>
          )}
        </div>

        {/* Pagination */}
        {pageCount > 1 && (
          <div className="pagination">
            {page > 1 && (
              <Link href={`/products/requests?page=${page - 1}`} className="page-link">
                ← Previous
              </Link>
            )}
            <span className="page-info">
              Page {page} of {pageCount}
            </span>
            {page < pageCount && (
              <Link href={`/products/requests?page=${page + 1}`} className="page-link">
                Next →
              </Link>
            )}
          </div>
        )}
      </div>

      <style>{`
        .page-container {
          max-width: 1400px;
          margin: 0 auto;
          padding: 20px;
        }

        .page-header {
          margin-bottom: 30px;
        }

        .page-header h1 {
          font-size: 28px;
          margin-bottom: 10px;
        }

        .page-meta {
          display: flex;
          gap: 20px;
          font-size: 14px;
          color: #666;
        }

        .approval-forms-section {
          background: #f9f9f9;
          border-radius: 8px;
          padding: 20px;
          margin-bottom: 30px;
        }

        .approval-forms-section h2 {
          font-size: 18px;
          margin-bottom: 15px;
        }

        .forms-grid {
          display: grid;
          grid-template-columns: repeat(auto-fit, minmax(400px, 1fr));
          gap: 20px;
        }

        .filter-controls {
          display: flex;
          gap: 30px;
          margin-bottom: 30px;
          flex-wrap: wrap;
        }

        .filter-group {
          display: flex;
          align-items: center;
          gap: 10px;
        }

        .filter-group label {
          font-weight: 500;
          white-space: nowrap;
        }

        .button-group {
          display: flex;
          gap: 5px;
        }

        .filter-button {
          padding: 6px 12px;
          border: 1px solid #ddd;
          border-radius: 4px;
          background: white;
          text-decoration: none;
          color: #333;
          cursor: pointer;
          font-size: 14px;
          transition: all 0.2s;
        }

        .filter-button:hover {
          border-color: #666;
          background: #f5f5f5;
        }

        .filter-button.active {
          background: #333;
          color: white;
          border-color: #333;
        }

        .requests-list {
          margin-bottom: 30px;
        }

        .empty-state {
          text-align: center;
          padding: 60px 20px;
          color: #666;
        }

        .empty-state p {
          margin: 10px 0;
        }

        .text-muted {
          font-size: 14px;
          color: #999;
        }

        .requests-table {
          border: 1px solid #ddd;
          border-radius: 8px;
          overflow: hidden;
        }

        .table-header {
          display: grid;
          grid-template-columns: 100px 1fr 150px 120px 120px;
          gap: 10px;
          background: #f5f5f5;
          border-bottom: 2px solid #ddd;
          padding: 15px;
          font-weight: 500;
          font-size: 14px;
          position: sticky;
          top: 0;
        }

        .table-row {
          display: grid;
          grid-template-columns: 100px 1fr 150px 120px 120px;
          gap: 10px;
          padding: 15px;
          border-bottom: 1px solid #eee;
          align-items: start;
        }

        .table-row:last-child {
          border-bottom: none;
        }

        .col-action {
          display: flex;
          gap: 5px;
        }

        .type-badge {
          display: inline-block;
          padding: 4px 8px;
          background: #e3f2fd;
          color: #1976d2;
          border-radius: 4px;
          font-size: 12px;
          font-weight: 500;
        }

        .detail-info {
          display: flex;
          flex-direction: column;
          gap: 4px;
        }

        .detail-name {
          font-weight: 500;
          color: #333;
        }

        .detail-sku {
          font-size: 13px;
          color: #666;
        }

        .detail-reason {
          font-size: 13px;
          color: #999;
          font-style: italic;
        }

        .requester-name {
          font-weight: 500;
          font-size: 14px;
        }

        .requester-email {
          font-size: 12px;
          color: #666;
        }

        .date-submitted {
          font-size: 14px;
        }

        .date-time {
          font-size: 12px;
          color: #666;
        }

        .pagination {
          display: flex;
          justify-content: center;
          align-items: center;
          gap: 20px;
          padding: 20px;
        }

        .page-link {
          padding: 8px 16px;
          border: 1px solid #ddd;
          border-radius: 4px;
          text-decoration: none;
          color: #333;
          transition: all 0.2s;
        }

        .page-link:hover {
          background: #f5f5f5;
          border-color: #666;
        }

        .page-info {
          font-size: 14px;
          color: #666;
        }

        @media (max-width: 1024px) {
          .table-header,
          .table-row {
            grid-template-columns: 80px 1fr 100px 100px;
          }
        }

        @media (max-width: 640px) {
          .table-header,
          .table-row {
            grid-template-columns: 1fr;
            gap: 5px;
          }

          .forms-grid {
            grid-template-columns: 1fr;
          }

          .filter-controls {
            flex-direction: column;
            gap: 15px;
          }
        }
      `}</style>
    </WorkspaceShell>
  );
}
