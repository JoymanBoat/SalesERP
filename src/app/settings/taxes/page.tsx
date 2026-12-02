import { MembershipRole } from "@prisma/client";
import Link from "next/link";

import { CustomTaxSettings } from "@/components/custom-tax-settings";
import { PosSettingsForm } from "@/components/pos-settings-form";
import { WorkspaceShell } from "@/components/workspace-shell";
import { businessDateInTimeZone } from "@/lib/pos";
import { GRA_TAX_INFORMATION_URL, resolveTaxRatesAt, TAX_DISCLAIMER } from "@/lib/tax";
import { getTaxSchedule } from "@/lib/tax-schedule";
import { prisma } from "@/lib/prisma";
import { getWorkspace } from "@/lib/workspace";

export default async function TaxSettingsPage() {
  const { session, membership, organization, store } = await getWorkspace({
    allowedRoles: [MembershipRole.OWNER, MembershipRole.MANAGER], feature: "pos", operation: "view",
  });
  const schedule = await getTaxSchedule(prisma, organization.id);
  const today = businessDateInTimeZone(new Date(), organization.timezone);
  const history = schedule.history.toSorted((a, b) => b.effectiveFrom.localeCompare(a.effectiveFrom) || a.component.localeCompare(b.component));
  const rates = resolveTaxRatesAt(history, today);
  return (
    <WorkspaceShell
      activeSection="settings" membershipId={membership.id} organizationId={organization.id}
      organizationName={organization.name} storeId={store.id} storeName={store.name}
      currency={organization.currency} userName={session.user.name ?? session.user.email ?? "User"} role={membership.role}
    >
      <header className="workspace-header">
        <div>
          <p className="breadcrumbs"><Link href="/settings">Settings</Link> / Taxes</p>
          <h1>Tax settings</h1>
          <p className="header-note">Manage tax rates and their effective dates.</p>
          <Link className="report-export-link workspace-back-link" href="/settings">Back to settings</Link>
        </div>
      </header>
      <section id="tax-settings" className="data-panel pos-tax-panel">
        <div className="panel-title-row"><div><h2>VAT, NHIL and GETFund</h2><p>Each rate applies separately to the discounted taxable base. Held carts snapshot the rates when saved; completed sales are unchanged. Rates default to 0%.</p></div></div>
        <PosSettingsForm rates={rates} today={today} history={history} />
        <p className="register-shift-disclaimer">{TAX_DISCLAIMER} <a href={GRA_TAX_INFORMATION_URL} target="_blank" rel="noreferrer">GRA VAT information</a>. Product treatments (standard, zero-rated, exempt, relieved) are set on the product; only standard items are taxed.</p>
      </section>
      <CustomTaxSettings taxes={schedule.custom} today={today} />
      <footer className="workspace-footer"><span>{organization.name}</span><span>{store.name} · {organization.currency}</span></footer>
    </WorkspaceShell>
  );
}
