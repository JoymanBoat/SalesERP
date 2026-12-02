"use client";

import { useActionState, useState } from "react";

import { receivePurchaseOrder } from "@/app/purchasing/actions";

const initialState = { status: "idle" as const, message: "" };

export function WarehouseReceiptForm({
  orderId,
  storeId,
  items,
}: {
  orderId: string;
  storeId: string;
  items: { id: string; productName: string; sku: string; orderedQuantity: number; receivedQuantity: number }[];
}) {
  const [state, action, pending] = useActionState(receivePurchaseOrder, initialState);
  const [quantities, setQuantities] = useState(items.map(() => "0"));

  return (
    <form action={action} className="purchase-receive-form">
      <input type="hidden" name="purchaseOrderId" value={orderId} />
      <input type="hidden" name="workspaceStoreId" value={storeId} />
      <input type="hidden" name="lines" value={JSON.stringify(items.map((item, index) => ({
        itemId: item.id,
        quantity: Number(quantities[index]),
      })))} />
      {items.map((item, index) => (
        <div className="purchase-order-item" key={item.id}>
          <span>
            <strong>{item.productName}</strong>
            <small>{item.sku} · {item.receivedQuantity}/{item.orderedQuantity} received</small>
          </span>
          <label>Receive
            <input
              aria-label={`Receive ${item.productName}`}
              type="number"
              min="0"
              max={item.orderedQuantity - item.receivedQuantity}
              step="1"
              required
              value={quantities[index]}
              onChange={(event) => {
                const value = event.currentTarget.value;
                setQuantities((current) => current.map((quantity, lineIndex) => lineIndex === index ? value : quantity));
              }}
            />
          </label>
        </div>
      ))}
      {state.message && <p className={state.status === "error" ? "form-error" : "form-success"} role={state.status === "error" ? "alert" : "status"}>{state.message}</p>}
      <button className="button-quiet purchase-receive-button" type="submit" disabled={pending}>
        {pending ? "Recording receipt..." : "Receive entered quantities"}
      </button>
    </form>
  );
}
