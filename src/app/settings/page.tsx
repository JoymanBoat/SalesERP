import { MembershipRole } from "@prisma/client";
import { ArrowRight, Building2, ReceiptText, Tags, CreditCard } from "lucide-react";
import Link from "next/link";

import { WorkspaceShell } from "@/components/workspace-shell";
import { getWorkspace } from "@/lib/workspace";

export default async function SettingsPage() {
  const { session, membership, organization, store } = await getWorkspace({
    allowedRoles: [MembershipRole.OWNER, MembershipRole.MANAGER, MembershipRole.ACCOUNTANT], operation: "view",
  });
  return (
    <WorkspaceShell
      activeSection="settings" membershipId={membership.id} organizationId={organization.id}
      organizationName={organization.name} storeId={store.id} storeName={store.name}
      currency={organization.currency} userName={session.user.name ?? session.user.email ?? "User"} role={membership.role}
    >
      <header className="workspace-header">
        <div>
          <p className="breadcrumbs"><Link href="/dashboard">Workspace</Link> / Settings</p>
          <h1>Settings</h1>
          <p className="header-note">Choose what you would like to manage.</p>
        </div>
      </header>
      <div className="settings-cards">
        {membership.role === MembershipRole.OWNER && (
          <Link className="settings-card" href="/settings/company">
            <span className="settings-card-icon"><Building2 size={22} aria-hidden="true" /></span>
            <h2>Company information</h2>
            <p>Update your business details and receipt logo.</p>
            <span className="settings-card-link">Manage company <ArrowRight size={16} aria-hidden="true" /></span>
          </Link>
        )}
        {membership.role !== MembershipRole.ACCOUNTANT && <Link className="settings-card" href="/settings/taxes">
          <span className="settings-card-icon"><ReceiptText size={22} aria-hidden="true" /></span>
          <h2>Taxes</h2>
          <p>Manage VAT, NHIL, GETFund and additional tax types.</p>
          <span className="settings-card-link">Manage taxes <ArrowRight size={16} aria-hidden="true" /></span>
        </Link>}
        {membership.role === MembershipRole.OWNER && (
          <Link className="settings-card" href="/settings/payment-modes">
            <span className="settings-card-icon"><CreditCard size={22} aria-hidden="true" /></span>
            <h2>Payment Methods</h2>
            <p>Configure payment methods available at the point of sale.</p>
            <span className="settings-card-link">Manage payment methods <ArrowRight size={16} aria-hidden="true" /></span>
          </Link>
        )}
        <Link className="settings-card" href="/settings/expense-categories">
          <span className="settings-card-icon"><Tags size={22} aria-hidden="true" /></span>
          <h2>Expense categories</h2>
          <p>Manage categories used for recording expenses.</p>
          <span className="settings-card-link">Manage expense categories <ArrowRight size={16} aria-hidden="true" /></span>
        </Link>
        {membership.role === MembershipRole.OWNER && (
          <Link className="settings-card" href="/settings/categories">
            <span className="settings-card-icon"><Tags size={22} aria-hidden="true" /></span>
            <h2>Item categories</h2>
            <p>Organize your products with categories.</p>
            <span className="settings-card-link">Manage categories <ArrowRight size={16} aria-hidden="true" /></span>
          </Link>
        )}
        {membership.role === MembershipRole.OWNER && (
          <Link className="settings-card" href="/settings/packaging">
            <span className="settings-card-icon"><Tags size={22} aria-hidden="true" /></span>
            <h2>Packaging and unit types</h2>
            <p>Manage package and base unit choices for products.</p>
            <span className="settings-card-link">Manage types <ArrowRight size={16} aria-hidden="true" /></span>
          </Link>
        )}
      </div>
      <footer className="workspace-footer"><span>{organization.name}</span><span>{store.name} · {organization.currency}</span></footer>
    </WorkspaceShell>
  );
}
