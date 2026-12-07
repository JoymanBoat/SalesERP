"use client";

import { useActionState, useEffect, useRef, useState } from "react";

import { saveExpense, voidExpense } from "@/app/expenses/actions";

const initialState = { status: "idle" as const, message: "" };

type ExpenseFormData = {
  id: string;
  revision: number;
  date: string;
  description: string;
  category: string;
  amount: string;
  note: string;
  hasReceipt: boolean;
};

export function ExpenseForm({ storeId, requestKey, today, categories, expense }: {
  storeId: string; requestKey: string; today: string; categories: string[]; expense?: ExpenseFormData;
}) {
  const [state, action, pending] = useActionState(saveExpense, initialState);
  const [key, setKey] = useState(requestKey);
  const ref = useRef<HTMLFormElement>(null);
  useEffect(() => {
    if (state.status === "success" && !expense) {
      ref.current?.reset();
      setKey(crypto.randomUUID());
    }
  }, [state, expense]);
  return <form action={action} className="inventory-count-form" ref={ref}>
    <input type="hidden" name="workspaceStoreId" value={storeId} />
    {expense ? <><input type="hidden" name="expenseId" value={expense.id} /><input type="hidden" name="revision" value={expense.revision} /></> : <input type="hidden" name="requestKey" value={key} />}
    <label>Date<input name="date" type="date" defaultValue={expense?.date ?? today} required /></label>
    <label>Description<input name="description" minLength={2} maxLength={160} defaultValue={expense?.description} required /></label>
    <label>Category<select name="category" defaultValue={expense?.category ?? ""} required><option value="" disabled>Select a category</option>{categories.map((category) => <option key={category} value={category}>{category}</option>)}</select></label>
    <label>Amount (GHS)<input name="amount" type="number" min="0.01" max="9999999999.99" step="0.01" defaultValue={expense?.amount} required /></label>
    <label>Note (optional)<input name="note" maxLength={500} defaultValue={expense?.note ?? ""} /></label>
    <label>Receipt (optional; PNG, JPEG or PDF, up to 4 MB)<input name="receipt" type="file" accept="image/png,image/jpeg,application/pdf" /></label>
    {expense?.hasReceipt && <label><input type="checkbox" name="removeReceipt" /> Remove existing receipt</label>}
    <button className="button-primary" type="submit" disabled={pending || categories.length === 0}>{pending ? "Saving..." : expense ? "Save changes" : "Record expense"}</button>
    {state.message && <span className={state.status === "error" ? "inline-error" : "inline-success"} role={state.status === "error" ? "alert" : "status"}>{state.message}</span>}
  </form>;
}

export function ExpenseVoidForm({ expenseId, revision, storeId }: { expenseId: string; revision: number; storeId: string }) {
  const [state, action, pending] = useActionState(voidExpense, initialState);
  return <form action={action} className="inventory-count-form">
    <input type="hidden" name="workspaceStoreId" value={storeId} />
    <input type="hidden" name="expenseId" value={expenseId} />
    <input type="hidden" name="revision" value={revision} />
    <label>Reason for voiding<input name="reason" minLength={3} maxLength={160} required /></label>
    <button className="button-quiet" type="submit" disabled={pending}>{pending ? "Voiding..." : "Void expense"}</button>
    {state.message && <span className={state.status === "error" ? "inline-error" : "inline-success"} role={state.status === "error" ? "alert" : "status"}>{state.message}</span>}
  </form>;
}
