"use client";

import { useActionState } from "react";

import { saveCompany, type CompanyActionState } from "@/app/settings/company/actions";

const initialState: CompanyActionState = { status: "idle", message: "" };

export function CompanySettingsForm({ company }: {
  company: { name: string; address: string; phone: string; email: string; taxId: string; hasLogo: boolean };
}) {
  const [state, action, pending] = useActionState(saveCompany, initialState);
  return (
    <form action={action} className="record-form company-settings-form">
      <label>Company name<input name="name" defaultValue={company.name} maxLength={120} required /></label>
      <label>Address<textarea name="address" defaultValue={company.address} maxLength={250} /></label>
      <label>Phone<input name="phone" type="tel" defaultValue={company.phone} maxLength={40} /></label>
      <label>Email<input name="email" type="email" defaultValue={company.email} maxLength={254} /></label>
      <label>Tax identification number<input name="taxId" defaultValue={company.taxId} maxLength={80} /></label>
      <label>Receipt logo<input name="logo" type="file" accept="image/png,image/jpeg" /></label>
      <p className="form-intro">PNG or JPEG, up to 256 KB. Leave empty to keep the current logo.</p>
      {company.hasLogo && <label><input name="removeLogo" type="checkbox" /> Remove current logo</label>}
      <button className="button-primary" type="submit" disabled={pending}>{pending ? "Saving..." : "Save company information"}</button>
      {state.message && <p className={state.status === "error" ? "form-error" : "form-success"} role={state.status === "error" ? "alert" : "status"}>{state.message}</p>}
    </form>
  );
}
