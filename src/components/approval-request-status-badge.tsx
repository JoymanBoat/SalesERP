'use client';

import { ProductApprovalRequestStatus } from '@prisma/client';

export function ApprovalRequestStatusBadge({
  status,
}: {
  status: ProductApprovalRequestStatus;
}) {
  const statusConfig: Record<
    ProductApprovalRequestStatus,
    { label: string; color: string; background: string }
  > = {
    [ProductApprovalRequestStatus.PENDING]: {
      label: 'Pending',
      color: '#ff9800',
      background: '#fff3e0',
    },
    [ProductApprovalRequestStatus.APPROVED]: {
      label: 'Approved',
      color: '#4caf50',
      background: '#e8f5e9',
    },
    [ProductApprovalRequestStatus.REJECTED]: {
      label: 'Rejected',
      color: '#f44336',
      background: '#ffebee',
    },
  };

  const config = statusConfig[status];

  return (
    <span
      className="status-badge"
      style={{
        color: config.color,
        backgroundColor: config.background,
        padding: '4px 8px',
        borderRadius: '4px',
        fontSize: '12px',
        fontWeight: 500,
        display: 'inline-block',
      }}
    >
      {config.label}
    </span>
  );
}
