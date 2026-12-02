"use client";

import { useActionState } from "react";

import { decidePosApproval } from "@/app/pos/approvals/actions";

export function PosApprovalDecision({ id }: { id: string }) {
  const [state, action, pending] = useActionState(decidePosApproval, { status: "idle" as const, message: "" });
  return <form action={action} className="adjustment-form">
    <input type="hidden" name="id" value={id} />
    <button className="button-quiet" name="decision" value="approve" disabled={pending}>Approve and apply</button>
    <button className="button-quiet" name="decision" value="reject" disabled={pending}>Reject</button>
    {state.message && <span className={state.status === "error" ? "inline-error" : "inline-success"} role={state.status === "error" ? "alert" : "status"}>{state.message}</span>}
  </form>;
}
