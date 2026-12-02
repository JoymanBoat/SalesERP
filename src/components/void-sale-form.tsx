"use client";

import { useActionState, useEffect, useState } from "react";

import { voidSale } from "@/app/pos/actions";
import { requestPosApproval } from "@/app/pos/approvals/actions";

const initialState = { status: "idle" as const, message: "" };

export function VoidSaleForm({ orderId, number, canManage }: { orderId: string; number: number; canManage: boolean }) {
  const [state, action, pending] = useActionState(canManage ? voidSale : requestPosApproval, initialState);
  const [key, setKey] = useState("");
  useEffect(() => { setKey(crypto.randomUUID()); }, []);

  return (
    <form action={action} className="pos-void-form" onSubmit={(event) => {
      if (canManage && !window.confirm(`Void held sale #${number}? This cannot be undone.`)) event.preventDefault();
    }}>
      <input type="hidden" name="orderId" value={orderId} />
      {!canManage && <><input type="hidden" name="type" value="VOID" /><input type="hidden" name="idempotencyKey" value={key} /></>}
      <label>
        Void reason
        <input name="reason" type="text" minLength={3} maxLength={160} required placeholder="Reason for voiding this cart" />
      </label>
      {state.message && <span className={state.status === "error" ? "inline-error" : "inline-success"} role={state.status === "error" ? "alert" : "status"}>{state.message}</span>}
      <button className="button-quiet purchase-cancel-button" type="submit" disabled={pending || (!canManage && (!key || state.status === "success"))}>{pending ? "Saving..." : canManage ? "Void held sale" : "Request void approval"}</button>
    </form>
  );
}
