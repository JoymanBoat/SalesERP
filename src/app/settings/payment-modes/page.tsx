import { MembershipRole } from "@prisma/client";
import { CreditCard, ArrowLeft } from "lucide-react";
import Link from "next/link";

import { WorkspaceShell } from "@/components/workspace-shell";
import { getWorkspace } from "@/lib/workspace";
import { prisma } from "@/lib/prisma";
import PaymentModesForm from "./payment-modes-form";

export default async function PaymentModesPage() {
  const { session, membership, organization, store } = await getWorkspace({
    allowedRoles: [MembershipRole.OWNER],
    operation: "view",
  });

  const paymentModes = await prisma.paymentModeSetting.findMany({
    where: { organizationId: organization.id },
    orderBy: { displayOrder: "asc" },
  });

  const predefinedModes = ["CASH", "MOMO", "CHEQUE", "BANK_TRANSFER", "OTHER"] as const;
  const modesMap = new Map(paymentModes.map((m) => [m.mode, m]));
  const modesData = predefinedModes.map((mode) => ({
    mode,
    customName: modesMap.get(mode)?.customName ?? null,
    enabled: modesMap.get(mode)?.enabled ?? mode === "CASH",
    displayOrder: modesMap.get(mode)?.displayOrder ?? predefinedModes.indexOf(mode),
  }));

  return (
    <WorkspaceShell
      activeSection="settings"
      membershipId={membership.id}
      organizationId={organization.id}
      organizationName={organization.name}
      storeId={store.id}
      storeName={store.name}
      currency={organization.currency}
      userName={session.user.name ?? session.user.email ?? "User"}
      role={membership.role}
    >
      <header className="workspace-header">
        <div>
          <p className="breadcrumbs">
            <Link href="/dashboard">Workspace</Link> / <Link href="/settings">Settings</Link> / Payment Methods
          </p>
          <h1>Payment Methods</h1>
          <p className="header-note">Configure payment methods available at the point of sale.</p>
        </div>
      </header>

      <div className="data-panel">
        <div className="panel-title-row">
          <div>
            <h2>Payment Method Configuration</h2>
            <p>Enable or disable payment methods and set their display order. At least one method must be enabled.</p>
          </div>
        </div>

        <PaymentModesForm
          modes={modesData}
          organizationId={organization.id}
          organizationName={organization.name}
        />
      </div>

      <footer className="workspace-footer">
        <span>{organization.name}</span>
        <span>{store.name} · {organization.currency}</span>
      </footer>
    </WorkspaceShell>
  );
}
