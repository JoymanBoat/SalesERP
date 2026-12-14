'use client';

import { useActionState, useEffect, useRef, useState } from 'react';

import { submitProductRequest, type ApprovalActionResult } from '@/app/products/requests/actions';

const initialState: ApprovalActionResult = { status: 'idle', message: '' };

export function ProductApprovalRequestForm() {
  const [state, action, pending] = useActionState(submitProductRequest, initialState);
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
      <summary className="form-summary">Request New Product</summary>
      <form action={action} className="product-request-form" ref={formRef}>
        <input type="hidden" name="workspaceOrganizationId" value="" />
        
        <div className="form-group">
          <label htmlFor="productName">Product Name *</label>
          <input
            id="productName"
            name="productName"
            type="text"
            placeholder="e.g., Widget Pro"
            minLength={1}
            maxLength={255}
            required
            className="form-input"
          />
        </div>

        <div className="form-group">
          <label htmlFor="productSku">SKU *</label>
          <input
            id="productSku"
            name="productSku"
            type="text"
            placeholder="e.g., WP-001"
            minLength={1}
            maxLength={100}
            required
            className="form-input"
          />
        </div>

        <div className="form-group">
          <label htmlFor="baseUnitName">Base Unit Name *</label>
          <input
            id="baseUnitName"
            name="baseUnitName"
            type="text"
            placeholder="e.g., piece, box, kg"
            minLength={1}
            maxLength={50}
            required
            className="form-input"
          />
        </div>

        <div className="form-group">
          <label htmlFor="categoryId">Category (optional)</label>
          <input
            id="categoryId"
            name="categoryId"
            type="text"
            placeholder="Category ID (optional)"
            maxLength={40}
            className="form-input"
          />
          <small className="form-hint">Leave blank to auto-categorize</small>
        </div>

        <div className="form-group">
          <label htmlFor="reason">Reason (optional)</label>
          <textarea
            id="reason"
            name="reason"
            placeholder="Why is this product needed?"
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

        .product-request-form {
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
