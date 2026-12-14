'use client';

import { useActionState, useEffect, useRef, useState } from 'react';

import { submitStockRequest, type ApprovalActionResult } from '@/app/products/requests/actions';

const initialState: ApprovalActionResult = { status: 'idle', message: '' };

export function StockApprovalRequestForm() {
  const [state, action, pending] = useActionState(submitStockRequest, initialState);
  const [expanded, setExpanded] = useState(false);
  const formRef = useRef<HTMLFormElement>(null);

  useEffect(() => {
    if (state.status === 'success') {
      formRef.current?.reset();
      setExpanded(false);
      // Auto-collapse after success
      setTimeout(() => {
        if (state.message) {
          // Message displayed, can stay open or close based on preference
        }
      }, 2000);
    }
  }, [state]);

  return (
    <details open={expanded} onToggle={(e) => setExpanded(e.currentTarget.open)}>
      <summary className="form-summary">Request Stock Addition</summary>
      <form action={action} className="stock-request-form" ref={formRef}>
        <input type="hidden" name="workspaceOrganizationId" value="" />

        <div className="form-group">
          <label htmlFor="variantId">Product Variant *</label>
          <input
            id="variantId"
            name="variantId"
            type="text"
            placeholder="Enter variant ID or SKU"
            minLength={1}
            maxLength={40}
            required
            className="form-input"
          />
          <small className="form-hint">
            The ID of the product variant to add stock to
          </small>
        </div>

        <div className="form-group">
          <label htmlFor="quantity">Quantity *</label>
          <input
            id="quantity"
            name="quantity"
            type="number"
            placeholder="0"
            min="1"
            max="1000000"
            step="1"
            required
            className="form-input"
          />
        </div>

        <div className="form-group">
          <label htmlFor="storeId">Store (optional)</label>
          <input
            id="storeId"
            name="storeId"
            type="text"
            placeholder="Leave blank for default store"
            maxLength={40}
            className="form-input"
          />
          <small className="form-hint">Leave blank to use your current store</small>
        </div>

        <div className="form-group">
          <label htmlFor="reason">Reason (optional)</label>
          <textarea
            id="reason"
            name="reason"
            placeholder="Why is more stock needed?"
            maxLength={1000}
            className="form-textarea"
            rows={3}
          />
        </div>

        <div className="form-actions">
          <button type="submit" disabled={pending} className="button-primary">
            {pending ? 'Submitting...' : 'Submit for Approval'}
          </button>
        </div>

        {state.message && (
          <div
            className={state.status === 'error' ? 'form-error' : 'form-success'}
            role={state.status === 'error' ? 'alert' : 'status'}
          >
            {state.message}
          </div>
        )}
      </form>

      <style>{`
        details {
          border: 1px solid #ddd;
          border-radius: 6px;
          padding: 0;
          margin-bottom: 15px;
        }

        details[open] {
          padding: 15px;
        }

        .form-summary {
          cursor: pointer;
          padding: 15px;
          font-weight: 500;
          display: flex;
          justify-content: space-between;
          align-items: center;
          user-select: none;
        }

        .form-summary::-webkit-details-marker {
          display: none;
        }

        .form-summary::before {
          content: '▶';
          display: inline-block;
          transition: transform 0.2s;
          margin-right: 10px;
          font-size: 12px;
        }

        details[open] .form-summary::before {
          transform: rotate(90deg);
        }

        .stock-request-form {
          display: flex;
          flex-direction: column;
          gap: 15px;
        }

        .form-group {
          display: flex;
          flex-direction: column;
          gap: 5px;
        }

        .form-group label {
          font-weight: 500;
          font-size: 14px;
          color: #333;
        }

        .form-input,
        .form-textarea {
          padding: 8px 10px;
          border: 1px solid #ddd;
          border-radius: 4px;
          font-family: inherit;
          font-size: 14px;
        }

        .form-input:focus,
        .form-textarea:focus {
          outline: none;
          border-color: #333;
          box-shadow: 0 0 0 2px rgba(0, 0, 0, 0.1);
        }

        .form-textarea {
          resize: vertical;
        }

        .form-hint {
          font-size: 12px;
          color: #999;
        }

        .form-actions {
          display: flex;
          gap: 10px;
          margin-top: 10px;
        }

        .button-primary {
          padding: 10px 20px;
          background: #333;
          color: white;
          border: none;
          border-radius: 4px;
          cursor: pointer;
          font-weight: 500;
          font-size: 14px;
          transition: background 0.2s;
        }

        .button-primary:hover:not(:disabled) {
          background: #111;
        }

        .button-primary:disabled {
          opacity: 0.6;
          cursor: not-allowed;
        }

        .form-error {
          padding: 10px;
          background: #ffebee;
          color: #c62828;
          border: 1px solid #ef5350;
          border-radius: 4px;
          font-size: 14px;
        }

        .form-success {
          padding: 10px;
          background: #e8f5e9;
          color: #2e7d32;
          border: 1px solid #81c784;
          border-radius: 4px;
          font-size: 14px;
        }
      `}</style>
    </details>
  );
}
