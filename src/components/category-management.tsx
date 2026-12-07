"use client";

import { useActionState, useEffect, useRef, useState } from "react";

import { saveCategory, type CategoryActionState } from "@/app/settings/actions";

const initialState: CategoryActionState = { status: "idle", message: "" };

function CategoryForm({ category }: { category?: { id: string; name: string } }) {
  const [state, action, pending] = useActionState(saveCategory, initialState);
  const formRef = useRef<HTMLFormElement>(null);

  useEffect(() => {
    if (!category && state.status === "success") formRef.current?.reset();
  }, [category, state]);

  return (
    <form action={action} className="store-details-form" ref={formRef}>
      {category && <input type="hidden" name="categoryId" value={category.id} />}
      <label>{category ? `Rename ${category.name}` : "Category name"}
        <input name="name" defaultValue={category?.name ?? ""} required maxLength={80} />
      </label>
      <button className={category ? "button-quiet" : "button-primary"} type="submit" disabled={pending}>
        {pending ? "Saving..." : category ? "Save category" : "Add category"}
      </button>
      {state.message && <p className={state.status === "error" ? "form-error" : "form-success"} role={state.status === "error" ? "alert" : "status"}>{state.message}</p>}
    </form>
  );
}

export function CategoryManagement({ categories }: { categories: Array<{ id: string; name: string }> }) {
  const [editing, setEditing] = useState<{ id: string; name: string } | null>(null);
  const [adding, setAdding] = useState(false);
  return (
    <section id="categories" className="data-panel store-directory-panel">
      <div className="panel-title-row"><div><h2>Item categories</h2><p>Add or rename categories for your item catalog. Renaming updates the label on existing items.</p></div><div className="panel-title-actions"><span className="table-count">{categories.length} categories</span><button className="button-primary compact-action" type="button" onClick={() => setAdding(true)}>+ Add category</button></div></div>
      <div className="settings-table-wrap">
        <table className="settings-table">
          <thead><tr><th>Code</th><th>Name</th><th>Type</th><th>Parent</th><th>Items</th><th>Status</th></tr></thead>
          <tbody>{categories.map((category) => {
            const code = category.name.replace(/[^A-Za-z0-9]/g, "").slice(0, 4).toUpperCase() || "ITEM";
            return <tr key={category.id} onClick={() => setEditing(category)} tabIndex={0} onKeyDown={(event) => { if (event.key === "Enter" || event.key === " ") setEditing(category); }}>
              <td><strong>{code}</strong></td><td>{category.name}</td><td>ITEM</td><td>—</td><td>—</td>
              <td><span className="status-pill status-active">● ACTIVE</span></td>
            </tr>;
          })}</tbody>
        </table>
      </div>
      {categories.length === 0 && <p className="report-empty">No categories yet. Items can still be saved as uncategorized.</p>}
      <dialog className="settings-edit-dialog" open={editing !== null} onCancel={() => setEditing(null)}>
        {editing && <><div className="settings-dialog-header"><h2>Edit item category</h2><button type="button" onClick={() => setEditing(null)} aria-label="Close">×</button></div><CategoryForm category={editing} /></>}
      </dialog>
      <dialog className="settings-edit-dialog" open={adding} onCancel={() => setAdding(false)}>
        <div className="settings-dialog-header"><h2>Add item category</h2><button type="button" onClick={() => setAdding(false)} aria-label="Close">×</button></div>
        <CategoryForm />
      </dialog>
    </section>
  );
}
