import { MembershipRole } from "@prisma/client";
import Link from "next/link";

import { CompanySettingsForm } from "@/components/company-settings-form";
import { ReceiptCompanyInfo } from "@/components/receipt-company-info";
import { WorkspaceShell } from "@/components/workspace-shell";
import { prisma } from "@/lib/prisma";
import { getWorkspace } from "@/lib/workspace";

export default async function CompanySettingsPage() {
  const { session, membership, organization, store } = await getWorkspace({
    allowedRoles: [MembershipRole.OWNER], feature: "pos", operation: "view",
  });
  const profile = await prisma.organizationProfile.findUnique({ where: { organizationId: organization.id } });
  return (
    <WorkspaceShell
      activeSection="settings" membershipId={membership.id} organizationId={organization.id}
      organizationName={organization.name} storeId={store.id} storeName={store.name}
      currency={organization.currency} userName={session.user.name ?? session.user.email ?? "User"} role={membership.role}
    >
      <header className="workspace-header">
        <div>
          <p className="breadcrumbs"><Link href="/settings">Settings</Link> / Company</p>
          <h1>Company information</h1>
          <p className="header-note">These details appear on receipts, including shared receipts.</p>
          <Link className="report-export-link workspace-back-link" href="/settings">Back to settings</Link>
        </div>
      </header>
      <section className="data-panel company-settings-panel">
        <CompanySettingsForm company={{
          name: organization.name, address: profile?.address ?? "", phone: profile?.phone ?? "",
          email: profile?.email ?? "", taxId: profile?.taxId ?? "", hasLogo: Boolean(profile?.logo),
        }} />
        <div className="receipt-business"><ReceiptCompanyInfo name={organization.name} profile={profile} /></div>
      </section>
    </WorkspaceShell>
  );
}
