"use client";

import { useActionState, useEffect, useRef, useState } from "react";

import { receiveStockShipment, recordStockShipmentLoss } from "@/app/inventory/shipment-actions";

const initialState = { status: "idle" as const, message: "" };

export function InventoryShipmentSettlementForm({
  shipmentId,
  itemId,
  remaining,
  operation,
  requestKey,
  storeId,
}: {
  shipmentId: string;
  itemId: string;
  remaining: number;
  operation: "receive" | "loss";
  requestKey: string;
  storeId: string;
}) {
  const [state, action, pending] = useActionState(
    operation === "receive" ? receiveStockShipment : recordStockShipmentLoss,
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
  return (
    <form action={action} className="adjustment-form shipment-settlement-form" ref={formRef}>
      <input type="hidden" name="idempotencyKey" value={key} />
      <input type="hidden" name="workspaceStoreId" value={storeId} />
      <input type="hidden" name="shipmentId" value={shipmentId} />
      <input type="hidden" name="itemId" value={itemId} />
      <label>Quantity<input name="quantity" type="number" min="1" max={remaining} step="1" required /></label>
      {operation === "loss"
        ? <label>Loss reason<input name="reason" minLength={3} maxLength={160} required /></label>
        : <input name="reason" type="hidden" value="Receipt confirmed" />}
      <button className="button-quiet" type="submit" disabled={pending}>{pending ? "Saving..." : operation === "receive" ? "Receive" : "Record loss"}</button>
      {state.message && <span className={state.status === "error" ? "inline-error" : "inline-success"} role={state.status === "error" ? "alert" : "status"}>{state.message}</span>}
    </form>
  );
}
