"use client";

import { useActionState, useEffect, useRef, useState } from "react";

import { saveExpenseCategory } from "@/app/settings/expense-categories/actions";

function CategoryForm({ category }: { category?: { id: string; name: string } }) {
  const [state, action, pending] = useActionState(saveExpenseCategory, { status: "idle" as const, message: "" });
  const form = useRef<HTMLFormElement>(null);
  useEffect(() => { if (!category && state.status === "success") form.current?.reset(); }, [category, state]);
  return <form action={action} className="store-details-form" ref={form}>
    {category && <input type="hidden" name="id" value={category.id} />}
    <label>{category ? `Rename ${category.name}` : "Category name"}<input name="name" defaultValue={category?.name ?? ""} minLength={2} maxLength={80} required /></label>
    <button className={category ? "button-quiet" : "button-primary"} disabled={pending}>{pending ? "Saving..." : category ? "Save category" : "Add category"}</button>
    {state.message && <p className={state.status === "error" ? "form-error" : "form-success"} role={state.status === "error" ? "alert" : "status"}>{state.message}</p>}
  </form>;
}

export function ExpenseCategoryManagement({ categories }: { categories: { id: string; name: string }[] }) {
  const [editing, setEditing] = useState<{ id: string; name: string } | null>(null);
  return <section className="data-panel store-directory-panel">
    <div className="panel-title-row"><div><h2>Expense categories</h2><p>Add or rename categories for your expenses. Renaming updates existing expenses.</p></div></div>
    <CategoryForm />
    <div className="settings-tile-grid">{categories.map((category) => <button className="settings-tile" key={category.id} type="button" onClick={() => setEditing(category)}><strong>{category.name}</strong><span>Click to edit</span></button>)}</div>
    <dialog className="settings-edit-dialog" open={editing !== null} onCancel={() => setEditing(null)}>
      {editing && <><div className="settings-dialog-header"><h2>Edit expense category</h2><button type="button" onClick={() => setEditing(null)} aria-label="Close">×</button></div><CategoryForm category={editing} /></>}
    </dialog>
  </section>;
}
