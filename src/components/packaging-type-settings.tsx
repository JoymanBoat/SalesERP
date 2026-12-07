"use client";

import { useActionState, useEffect, useRef, useState } from "react";

import { savePackagingType, type PackagingTypeState } from "@/app/settings/packaging/actions";
import type { PackagingTypeKind, PackagingTypeOption } from "@/lib/packaging-types";

const initialState: PackagingTypeState = { status: "idle", message: "" };

function AddTypeForm({ kind }: { kind: PackagingTypeKind }) {
  const [state, action, pending] = useActionState(savePackagingType, initialState);
  const form = useRef<HTMLFormElement>(null);
  useEffect(() => {
    if (state.status === "success") form.current?.reset();
  }, [state]);
  return (
    <form action={action} className="store-details-form" ref={form}>
      <input type="hidden" name="kind" value={kind} />
      <input type="hidden" name="enabled" value="true" />
      <label>{kind === "UNIT" ? "New base unit type" : "New package type"}<input name="name" required maxLength={40} /></label>
      <button className="button-primary" type="submit" disabled={pending}>{pending ? "Saving..." : "Add type"}</button>
      {state.message && <p className={state.status === "error" ? "form-error" : "form-success"} role={state.status === "error" ? "alert" : "status"}>{state.message}</p>}
    </form>
  );
}

function TypeStatus({ option }: { option: PackagingTypeOption }) {
  const [state, action, pending] = useActionState(savePackagingType, initialState);
  return (
    <form action={action} className="store-details-form">
      <input type="hidden" name="kind" value={option.kind} />
      <input type="hidden" name="name" value={option.name} />
      <input type="hidden" name="enabled" value={String(!option.enabled)} />
      <strong>{option.name}</strong>
      <button className="button-quiet" type="submit" disabled={pending}>{pending ? "Saving..." : option.enabled ? "Disable" : "Enable"}</button>
      {state.message && <p className={state.status === "error" ? "form-error" : "form-success"} role={state.status === "error" ? "alert" : "status"}>{state.message}</p>}
    </form>
  );
}

export function PackagingTypeSettings({ options }: { options: PackagingTypeOption[] }) {
  const [editing, setEditing] = useState<PackagingTypeOption | null>(null);
  return (
    <>
      {(["UNIT", "PACKAGE"] as const).map((kind) => (
        <section className="data-panel store-directory-panel" key={kind}>
          <div className="panel-title-row"><div><h2>{kind === "UNIT" ? "Base unit types" : "Package types"}</h2><p>Disabled types remain on existing items but are unavailable for new selections.</p></div></div>
          <AddTypeForm kind={kind} />
          <div className="settings-tile-grid">
            {options.filter((option) => option.kind === kind).map((option) => <button className={`settings-tile${option.enabled ? "" : " is-disabled"}`} key={option.name} type="button" onClick={() => setEditing(option)}><strong>{option.name}</strong><span>{option.enabled ? "Enabled · click to manage" : "Disabled · click to manage"}</span></button>)}
          </div>
        </section>
      ))}
      <dialog className="settings-edit-dialog" open={editing !== null} onCancel={() => setEditing(null)}>
        {editing && <><div className="settings-dialog-header"><h2>Manage {editing.kind === "UNIT" ? "base unit" : "package"} type</h2><button type="button" onClick={() => setEditing(null)} aria-label="Close">×</button></div><TypeStatus option={editing} /></>}
      </dialog>
    </>
  );
}
