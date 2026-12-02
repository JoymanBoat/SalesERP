"use client";

import { useActionState, useEffect, useRef, useState } from "react";

import { dispatchStockShipment } from "@/app/inventory/shipment-actions";

const initialState = { status: "idle" as const, message: "" };

export function InventoryTransferForm({
  variants,
  stores,
  requestKey,
  storeId,
}: {
  variants: { id: string; name: string; productName: string; sku: string; available: number }[];
  stores: { id: string; name: string }[];
  requestKey: string;
  storeId: string;
}) {
  const [state, action, pending] = useActionState(dispatchStockShipment, initialState);
  const [lines, setLines] = useState([0]);
  const [key, setKey] = useState(requestKey);
  const nextLine = useRef(1);
  const formRef = useRef<HTMLFormElement>(null);

  useEffect(() => {
    if (state.status === "success") {
      formRef.current?.reset();
      setLines([nextLine.current++]);
      setKey(crypto.randomUUID());
    }
  }, [state]);

  return (
    <form action={action} className="record-form inventory-transfer-form" ref={formRef}>
      <input type="hidden" name="idempotencyKey" value={key} />
      <input type="hidden" name="workspaceStoreId" value={storeId} />
      <label>
        Destination location
        <select name="toStoreId" required defaultValue="">
          <option value="" disabled>Select a location</option>
          {stores.map((store) => <option key={store.id} value={store.id}>{store.name}</option>)}
        </select>
      </label>
      {lines.map((line, index) => (
        <div className="form-grid" key={line}>
          <label>
            Product variant {index + 1}
            <select name="variantId" required defaultValue="">
              <option value="" disabled>Select a variant</option>
              {variants.map((variant) => (
                <option key={variant.id} value={variant.id} disabled={variant.available < 1}>
                  {variant.productName} · {variant.name} · {variant.sku} · {variant.available} available
                </option>
              ))}
            </select>
          </label>
          <label>
            Quantity
            <input name="quantity" type="number" min="1" max="1000000" step="1" required />
          </label>
          {lines.length > 1 && <button className="button-quiet" type="button" onClick={() => setLines(lines.filter((value) => value !== line))}>Remove line</button>}
        </div>
      ))}
      <span className="field-hint">Variants are limited to the current stock table page. Each variant can appear once.</span>
      <button className="button-quiet" type="button" disabled={lines.length >= 25} onClick={() => setLines([...lines, nextLine.current++])}>Add product</button>
      <label>Reason or reference<input name="reason" minLength={3} maxLength={160} required placeholder="e.g. Replenishment request" /></label>
      {state.message && <p className={state.status === "error" ? "form-error" : "form-success"} role={state.status === "error" ? "alert" : "status"}>{state.message}</p>}
      <button className="button-primary" type="submit" disabled={pending || variants.length === 0 || stores.length === 0}>
        {pending ? "Dispatching..." : "Dispatch stock"}
      </button>
      {variants.length === 0 && <p className="permission-note">No active variants have stock records at this location.</p>}
    </form>
  );
}
