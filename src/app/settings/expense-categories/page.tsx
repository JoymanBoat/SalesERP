import { MembershipRole } from "@prisma/client";
import Link from "next/link";

import { ExpenseCategoryManagement } from "@/components/expense-category-management";
import { WorkspaceShell } from "@/components/workspace-shell";
import { prisma } from "@/lib/prisma";
import { getWorkspace } from "@/lib/workspace";

export default async function ExpenseCategoriesPage() {
  const { session, membership, organization, store } = await getWorkspace({
    allowedRoles: [MembershipRole.OWNER, MembershipRole.MANAGER, MembershipRole.ACCOUNTANT], operation: "view",
  });
  const categories = await prisma.expenseCategory.findMany({ where: { organizationId: organization.id }, orderBy: { name: "asc" }, select: { id: true, name: true } });
  return <WorkspaceShell activeSection="settings" membershipId={membership.id} organizationId={organization.id} organizationName={organization.name} storeId={store.id} storeName={store.name} currency={organization.currency} userName={session.user.name ?? session.user.email ?? "User"} role={membership.role}>
    <header className="workspace-header"><div><p className="breadcrumbs"><Link href="/settings">Settings</Link> / Expense categories</p><h1>Expense categories</h1><Link className="report-export-link workspace-back-link" href="/settings">Back to settings</Link></div></header>
    <ExpenseCategoryManagement categories={categories} />
  </WorkspaceShell>;
}
