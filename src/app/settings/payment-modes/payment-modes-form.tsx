"use client";

import { useActionState } from "react";
import { updatePaymentModes, type PaymentModeActionState } from "./actions";

type PaymentModeConfig = {
  mode: string;
  enabled: boolean;
  displayOrder: number;
};

const PAYMENT_MODES = {
  CASH: { label: "Cash", description: "Physical cash payments" },
  MOMO: { label: "Mobile Money (MoMo)", description: "Mobile money transfers (e.g., MTN, Vodafone)" },
  CHEQUE: { label: "Cheque", description: "Payment by cheque" },
  BANK_TRANSFER: { label: "Bank Transfer/Deposit", description: "Direct bank transfers or deposits" },
};

export default function PaymentModesForm({
  modes,
  organizationId,
  organizationName,
}: {
  modes: PaymentModeConfig[];
  organizationId: string;
  organizationName: string;
}) {
  const [state, formAction, isPending] = useActionState<PaymentModeActionState, FormData>(updatePaymentModes, {
    status: "idle",
    message: "",
  });

  const handleSubmit = (formData: FormData) => {
    const modesArray = modes.map((m) => ({
      mode: m.mode,
      enabled: (formData.get(`enabled-${m.mode}`) === "on"),
      displayOrder: parseInt(formData.get(`order-${m.mode}`) as string, 10) || 0,
    }));

    if (!modesArray.some((m) => m.enabled)) {
      alert("At least one payment method must be enabled.");
      return;
    }

    formData.set("modes", JSON.stringify(modesArray));
    formAction(formData);
  };

  return (
    <form action={handleSubmit} className="payment-modes-form">
      <input type="hidden" name="workspaceOrganizationId" value={organizationId} />

      <div className="payment-modes-list">
        {modes.map((mode) => (
          <div key={mode.mode} className="payment-mode-item">
            <div className="payment-mode-header">
              <label className="checkbox-label">
                <input
                  type="checkbox"
                  name={`enabled-${mode.mode}`}
                  defaultChecked={mode.enabled}
                  disabled={isPending}
                />
                <span>
                  <strong>{PAYMENT_MODES[mode.mode as keyof typeof PAYMENT_MODES]?.label || mode.mode}</strong>
                  <br />
                  <small>
                    {PAYMENT_MODES[mode.mode as keyof typeof PAYMENT_MODES]?.description || "Payment method"}
                  </small>
                </span>
              </label>
            </div>

            <div className="payment-mode-order">
              <label htmlFor={`order-${mode.mode}`}>Display Order:</label>
              <input
                id={`order-${mode.mode}`}
                type="number"
                name={`order-${mode.mode}`}
                min="0"
                defaultValue={mode.displayOrder}
                disabled={isPending}
              />
            </div>
          </div>
        ))}
      </div>

      {state.message && (
        <p
          className={state.status === "error" ? "form-error" : "form-success"}
          role={state.status === "error" ? "alert" : "status"}
        >
          {state.message}
        </p>
      )}

      <button type="submit" className="button-primary" disabled={isPending}>
        {isPending ? "Saving payment methods..." : "Save payment methods"}
      </button>

      <style jsx>{`
        .payment-modes-form {
          display: flex;
          flex-direction: column;
          gap: 1.5rem;
        }

        .payment-modes-list {
          display: flex;
          flex-direction: column;
          gap: 1rem;
        }

        .payment-mode-item {
          display: grid;
          grid-template-columns: 1fr auto;
          gap: 1rem;
          padding: 1rem;
          border: 1px solid var(--border-color, #ddd);
          border-radius: 6px;
          background-color: var(--bg-color, #fafafa);
        }

        .payment-mode-header {
          display: flex;
          align-items: flex-start;
        }

        .checkbox-label {
          display: flex;
          gap: 0.75rem;
          cursor: pointer;
          align-items: flex-start;
        }

        .checkbox-label input {
          margin-top: 2px;
        }

        .checkbox-label span {
          display: flex;
          flex-direction: column;
          gap: 0.25rem;
        }

        .checkbox-label strong {
          margin: 0;
        }

        .checkbox-label small {
          color: var(--text-secondary, #666);
          font-weight: normal;
        }

        .payment-mode-order {
          display: flex;
          flex-direction: column;
          gap: 0.5rem;
          align-items: flex-end;
        }

        .payment-mode-order label {
          font-size: 0.875rem;
          font-weight: 500;
        }

        .payment-mode-order input {
          width: 80px;
          padding: 0.5rem;
          border: 1px solid var(--border-color, #ddd);
          border-radius: 4px;
        }
      `}</style>
    </form>
  );
}
