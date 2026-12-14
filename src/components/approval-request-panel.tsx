'use client';

import { useActionState, useRef, useState } from 'react';

import { approveProductRequest, rejectProductRequest, type ApprovalActionResult } from '@/app/products/requests/actions';

const initialState: ApprovalActionResult = { status: 'idle', message: '' };

export function ApprovalRequestPanel({ requestId }: { requestId: string }) {
  const [showRejectForm, setShowRejectForm] = useState(false);
  const [approveState, approveAction, approvePending] = useActionState(
    approveProductRequest,
    initialState
  );
  const [rejectState, rejectAction, rejectPending] = useActionState(
    rejectProductRequest,
    initialState
  );
  const formRef = useRef<HTMLFormElement>(null);

  if (showRejectForm) {
    return (
      <div className="approval-panel reject-form">
        <form action={rejectAction} className="reject-form-content" ref={formRef}>
          <input type="hidden" name="requestId" value={requestId} />
          <input type="hidden" name="workspaceOrganizationId" value="" />
          <div className="form-group">
            <textarea
              name="reason"
              placeholder="Reason for rejection..."
              minLength={3}
              maxLength={500}
              required
              className="reject-textarea"
            />
          </div>
          <div className="form-actions">
            <button
              type="submit"
              disabled={rejectPending}
              className="button-danger"
            >
              {rejectPending ? 'Rejecting...' : 'Reject'}
            </button>
            <button
              type="button"
              onClick={() => setShowRejectForm(false)}
              className="button-secondary"
              disabled={rejectPending}
            >
              Cancel
            </button>
          </div>
          {rejectState.message && (
            <span
              className={
                rejectState.status === 'error'
                  ? 'inline-error'
                  : 'inline-success'
              }
              role={rejectState.status === 'error' ? 'alert' : 'status'}
            >
              {rejectState.message}
            </span>
          )}
        </form>
      </div>
    );
  }

  return (
    <div className="approval-panel">
      <form action={approveAction} className="approval-form">
        <input type="hidden" name="requestId" value={requestId} />
        <input type="hidden" name="workspaceOrganizationId" value="" />
        <button type="submit" disabled={approvePending} className="button-success">
          {approvePending ? 'Approving...' : 'Approve'}
        </button>
      </form>
      <button
        type="button"
        onClick={() => setShowRejectForm(true)}
        className="button-danger-outline"
      >
        Reject
      </button>
      {approveState.message && (
        <span
          className={
            approveState.status === 'error' ? 'inline-error' : 'inline-success'
          }
          role={approveState.status === 'error' ? 'alert' : 'status'}
        >
          {approveState.message}
        </span>
      )}

      <style>{`
        .approval-panel {
          display: flex;
          gap: 5px;
          align-items: center;
        }

        .approval-panel.reject-form {
          flex-direction: column;
          align-items: flex-start;
          gap: 10px;
          padding: 10px;
          background: #fff3e0;
          border-radius: 4px;
        }

        .reject-form-content {
          width: 100%;
          display: flex;
          flex-direction: column;
          gap: 8px;
        }

        .form-group {
          display: flex;
          flex-direction: column;
          gap: 4px;
        }

        .reject-textarea {
          padding: 8px;
          border: 1px solid #ddd;
          border-radius: 4px;
          font-family: inherit;
          font-size: 13px;
          resize: vertical;
          min-height: 60px;
        }

        .form-actions {
          display: flex;
          gap: 5px;
        }

        .button-success {
          padding: 6px 12px;
          background: #4caf50;
          color: white;
          border: none;
          border-radius: 4px;
          cursor: pointer;
          font-size: 12px;
          font-weight: 500;
          transition: background 0.2s;
        }

        .button-success:hover:not(:disabled) {
          background: #45a049;
        }

        .button-success:disabled {
          opacity: 0.6;
          cursor: not-allowed;
        }

        .button-danger {
          padding: 6px 12px;
          background: #f44336;
          color: white;
          border: none;
          border-radius: 4px;
          cursor: pointer;
          font-size: 12px;
          font-weight: 500;
          transition: background 0.2s;
        }

        .button-danger:hover:not(:disabled) {
          background: #da190b;
        }

        .button-danger:disabled {
          opacity: 0.6;
          cursor: not-allowed;
        }

        .button-danger-outline {
          padding: 6px 12px;
          background: white;
          color: #f44336;
          border: 1px solid #f44336;
          border-radius: 4px;
          cursor: pointer;
          font-size: 12px;
          font-weight: 500;
          transition: all 0.2s;
        }

        .button-danger-outline:hover {
          background: #ffebee;
        }

        .button-secondary {
          padding: 6px 12px;
          background: #e0e0e0;
          color: #333;
          border: none;
          border-radius: 4px;
          cursor: pointer;
          font-size: 12px;
          font-weight: 500;
          transition: background 0.2s;
        }

        .button-secondary:hover:not(:disabled) {
          background: #c0c0c0;
        }

        .button-secondary:disabled {
          opacity: 0.6;
          cursor: not-allowed;
        }

        .approval-form {
          display: contents;
        }

        .inline-error {
          display: block;
          color: #f44336;
          font-size: 12px;
          margin-top: 5px;
        }

        .inline-success {
          display: block;
          color: #4caf50;
          font-size: 12px;
          margin-top: 5px;
        }
      `}</style>
    </div>
  );
}
