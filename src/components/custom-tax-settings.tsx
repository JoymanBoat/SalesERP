"use client";

import { useActionState } from "react";

import { createCustomTax, endCustomTax, type CustomTaxActionState } from "@/app/settings/custom-taxes/actions";
import type { CustomTaxHistoryEntry } from "@/lib/tax";

const initialState: CustomTaxActionState = { status: "idle", message: "" };

function TaxEndForm({ tax, today }: { tax: CustomTaxHistoryEntry; today: string }) {
  const [state, action, pending] = useActionState(endCustomTax, initialState);
  return (
    <form action={action} className="pos-tax-settings">
      <input type="hidden" name="id" value={tax.id} />
      <label>Stops applying from<input type="date" name="endsBefore" defaultValue={tax.endsBefore ?? today} required /></label>
      <button className="button-quiet" type="submit" disabled={pending}>{pending ? "Saving..." : "Save end date"}</button>
      {state.message && <span className={state.status === "error" ? "inline-error" : "inline-success"} role={state.status === "error" ? "alert" : "status"}>{state.message}</span>}
    </form>
  );
}

export function CustomTaxSettings({ taxes, today }: { taxes: CustomTaxHistoryEntry[]; today: string }) {
  const [state, action, pending] = useActionState(createCustomTax, initialState);
  return (
    <section className="data-panel pos-tax-panel">
      <div className="panel-title-row"><div>
        <h2>Additional tax types</h2>
        <p>Each rate applies separately to the discounted price of standard-rated items. To change a rate, set its end date and add a new rate from that date. The end date is the first day the old rate does not apply.</p>
      </div></div>
      <form action={action} className="pos-tax-settings settings-tax-form">
        <label>Tax name<input name="name" maxLength={80} required /></label>
        <label>Rate (%)<input name="rate" type="number" min="0" max="100" step="0.01" required /></label>
        <label>Effective from<input name="effectiveFrom" type="date" defaultValue={today} required /></label>
        <button className="button-quiet" type="submit" disabled={pending}>{pending ? "Adding..." : "Add tax type"}</button>
        {state.message && <span className={state.status === "error" ? "inline-error" : "inline-success"} role={state.status === "error" ? "alert" : "status"}>{state.message}</span>}
      </form>
      {taxes.length > 0 && <div className="custom-tax-list">{taxes.map((tax) => (
        <div className="custom-tax-item" key={tax.id}>
          <div className="custom-tax-item-summary">
            <strong>{tax.name} ({tax.rate}%)</strong>
            <p>From {tax.effectiveFrom}{tax.endsBefore ? ` until ${tax.endsBefore} (exclusive)` : " · no end date"}</p>
          </div>
          <TaxEndForm tax={tax} today={today} />
        </div>
      ))}</div>}
    </section>
  );
}
