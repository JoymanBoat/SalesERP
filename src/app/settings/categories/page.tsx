import { MembershipRole } from "@prisma/client";
import Link from "next/link";

import { CategoryManagement } from "@/components/category-management";
import { WorkspaceShell } from "@/components/workspace-shell";
import { prisma } from "@/lib/prisma";
import { getWorkspace } from "@/lib/workspace";

export default async function CategorySettingsPage() {
  const { session, membership, organization, store } = await getWorkspace({
    allowedRoles: [MembershipRole.OWNER], feature: "pos", operation: "view",
  });
  const categories = await prisma.category.findMany({
    where: { organizationId: organization.id },
    orderBy: [{ name: "asc" }, { id: "asc" }],
    select: { id: true, name: true },
  });
  return (
    <WorkspaceShell
      activeSection="settings" membershipId={membership.id} organizationId={organization.id}
      organizationName={organization.name} storeId={store.id} storeName={store.name}
      currency={organization.currency} userName={session.user.name ?? session.user.email ?? "User"} role={membership.role}
    >
      <header className="workspace-header">
        <div>
          <p className="breadcrumbs"><Link href="/settings">Settings</Link> / Item categories</p>
          <h1>Item categories</h1>
          <p className="header-note">Organize your product catalog.</p>
          <Link className="report-export-link workspace-back-link" href="/settings">Back to settings</Link>
        </div>
      </header>
      <CategoryManagement categories={categories} />
      <footer className="workspace-footer"><span>{organization.name}</span><span>{store.name} · {organization.currency}</span></footer>
    </WorkspaceShell>
  );
}
