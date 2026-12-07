import { MembershipRole } from "@prisma/client";
import Link from "next/link";

import { PackagingTypeSettings } from "@/components/packaging-type-settings";
import { WorkspaceShell } from "@/components/workspace-shell";
import { resolvePackagingTypes } from "@/lib/packaging-types";
import { prisma } from "@/lib/prisma";
import { getWorkspace } from "@/lib/workspace";

export default async function PackagingSettingsPage() {
  const { session, membership, organization, store } = await getWorkspace({
    allowedRoles: [MembershipRole.OWNER], feature: "inventory", operation: "view",
  });
  const overrides = await prisma.packagingType.findMany({
    where: { organizationId: organization.id },
    select: { kind: true, name: true, enabled: true },
  });
  return (
    <WorkspaceShell activeSection="settings" membershipId={membership.id} organizationId={organization.id}
      organizationName={organization.name} storeId={store.id} storeName={store.name}
      currency={organization.currency} userName={session.user.name ?? session.user.email ?? "User"} role={membership.role}>
      <header className="workspace-header"><div>
        <p className="breadcrumbs"><Link href="/settings">Settings</Link> / Packaging types</p>
        <h1>Packaging and unit types</h1>
        <p className="header-note">Manage the choices available in your item catalog.</p>
        <Link className="report-export-link workspace-back-link" href="/settings">Back to settings</Link>
      </div></header>
      <PackagingTypeSettings options={resolvePackagingTypes(overrides)} />
      <footer className="workspace-footer"><span>{organization.name}</span><span>{store.name} · {organization.currency}</span></footer>
    </WorkspaceShell>
  );
}
