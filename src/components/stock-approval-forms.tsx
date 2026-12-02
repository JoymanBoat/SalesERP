"use client";

import { useActionState, useEffect, useRef, useState } from "react";

import { decideStockRequest, requestDamageWriteOff, requestStockAdjustment, requestStockCount } from "@/app/inventory/approval-actions";

const initialState = { status: "idle" as const, message: "" };

export function StockRequestForm({
  type, variantId, storeId, requestKey, quantity, available, stockRevision, inventoryLevelId,
}: {
  type: "adjustment" | "count" | "damage";
  variantId: string;
  storeId: string;
  requestKey: string;
  quantity: number;
  available: number;
  stockRevision: string;
  inventoryLevelId: string;
}) {
  const [state, action, pending] = useActionState(
    type === "adjustment" ? requestStockAdjustment : type === "count" ? requestStockCount : requestDamageWriteOff,
    initialState,
  );
  const [key, setKey] = useState(requestKey);
  const formRef = useRef<HTMLFormElement>(null);
  useEffect(() => {
    if (state.status === "success") {
      formRef.current?.reset();
      setKey(crypto.randomUUID());
    }
  }, [state]);

  const label = type === "adjustment" ? "Request adjustment" : type === "count" ? "Request count" : "Request damage write-off";
  return (
    <details className="inventory-count">
      <summary>{label}</summary>
      <form action={action} className="inventory-count-form" ref={formRef}>
        <input type="hidden" name="variantId" value={variantId} />
        <input type="hidden" name="workspaceStoreId" value={storeId} />
        <input type="hidden" name="idempotencyKey" value={key} />
        {type === "count" && <>
          <input type="hidden" name="expectedQuantity" value={quantity} />
          <input type="hidden" name="stockRevision" value={stockRevision} />
          <input type="hidden" name="inventoryLevelId" value={inventoryLevelId} />
        </>}
        <label>
          {type === "adjustment" ? "Quantity change (+ or -)" : type === "count" ? "Physical count" : `Damaged units (up to ${available} available)`}
          <input name={type === "adjustment" ? "quantityDelta" : type === "count" ? "countedQuantity" : "quantity"} type="number" step="1"
            min={type === "adjustment" ? -1000000 : type === "count" ? 0 : 1}
            max={type === "damage" ? available : 1000000}
            defaultValue={type === "count" ? quantity : undefined}
            disabled={type === "damage" && available < 1} required />
        </label>
        <label>Reason<input name="reason" type="text" minLength={3} maxLength={160} required /></label>
        <button className="button-quiet" type="submit" disabled={pending || (type === "damage" && available < 1)}>{pending ? "Submitting..." : label}</button>
        {state.message && <span className={state.status === "error" ? "inline-error" : "inline-success"} role={state.status === "error" ? "alert" : "status"}>{state.message}</span>}
      </form>
    </details>
  );
}

export function StockRequestDecisionForm({ requestId, storeId }: { requestId: string; storeId: string }) {
  const [state, action, pending] = useActionState(decideStockRequest, initialState);
  return (
    <form action={action} className="adjustment-form">
      <input type="hidden" name="requestId" value={requestId} />
      <input type="hidden" name="workspaceStoreId" value={storeId} />
      <button className="button-quiet" name="decision" value="approve" type="submit" disabled={pending}>Approve</button>
      <button className="button-quiet" name="decision" value="reject" type="submit" disabled={pending}>Reject</button>
      {state.message && <span className={state.status === "error" ? "inline-error" : "inline-success"} role={state.status === "error" ? "alert" : "status"}>{state.message}</span>}
    </form>
  );
}
