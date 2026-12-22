import Link from "next/link";

import { WorkspaceShell } from "@/components/workspace-shell";
import { getWorkspace } from "@/lib/workspace";

function renderManual(manual: string) {
  return manual.split(/\r?\n/).map((line, index) => {
    if (/^#{1,2}\s/.test(line)) {
      const level = line.match(/^#+/)?.[0].length ?? 2;
      const text = line.replace(/^#{1,2}\s+/, "").replace(/\*\*/g, "");
      return level === 1
        ? <h2 className="manual-heading manual-heading-major" key={index}>{text}</h2>
        : <h3 className="manual-heading" key={index}>{text}</h3>;
    }
    if (/^###\s/.test(line)) return <h4 className="manual-heading manual-heading-minor" key={index}>{line.replace(/^###\s+/, "").replace(/\*\*/g, "")}</h4>;
    if (/^\d+\.\s/.test(line) || /^-\s/.test(line)) return <p className="manual-list-line" key={index}>{line}</p>;
    if (!line.trim()) return <div className="manual-spacer" key={index} />;
    return <p className="manual-paragraph" key={index}>{line.replace(/\*\*/g, "")}</p>;
  });
}

async function getManualContent() {
  try {
    const response = await fetch(`${process.env.NEXTAUTH_URL || "https://apps.omniposafrica.com"}/help/manual-content`, { cache: "no-store" });
    if (!response.ok) throw new Error("Failed to fetch manual");
    const data = await response.json();
    return data.content || "";
  } catch (error) {
    console.error("Error fetching manual content:", error);
    return "";
  }
}

export default async function HelpPage() {
  const { session, membership, organization, store } = await getWorkspace({ operation: "view" });
  const manual = await getManualContent();
  return (
    <WorkspaceShell activeSection="help" membershipId={membership.id} organizationId={organization.id}
      organizationName={organization.name} storeId={store.id} storeName={store.name}
      currency={organization.currency} userName={session.user.name ?? session.user.email ?? "User"} role={membership.role}>
      <header className="workspace-header">
        <div><p className="breadcrumbs"><Link href="/dashboard">Workspace</Link> / Help</p><h1>Help and user manual</h1><p className="header-note">Practical guidance for daily work in OmniPOS.</p></div>
        <a className="button-primary" href="/help/manual.pdf" download>Download PDF manual</a>
      </header>
      <div className="help-grid">
        <article className="data-panel"><h2>Getting started</h2><p>Use the navigation to open Items, Inventory, Customers, Point of sale, Reports and Settings. Your role, selected store and subscription determine which actions are available.</p><ol><li>Confirm the active store and register before recording work.</li><li>Create items with a SKU, selling price and unit type.</li><li>Record opening stock or receive a purchase before selling.</li><li>Open a register shift before using Point of sale.</li></ol></article>
        <article className="data-panel"><h2>Inventory and stock movements</h2><p>Inventory is tracked in base units. Receipts, sales, transfers, adjustments and approved requests appear in the movement history. Use the item and movement filters to find an entry and review its reference and actor.</p></article>
        <article className="data-panel"><h2>Sales, returns and customers</h2><p>Search the item catalog at the register, build a cart, select a customer when needed, and complete payment. Refunds and returns require the permissions shown by your role and update stock and loyalty balances according to the transaction.</p></article>
        <article className="data-panel"><h2>Phone access</h2><p>Open <a href="https://apps.omniposafrica.com">apps.omniposafrica.com</a> on your phone and sign in with your account. Use the same hosted address on desktop and mobile so sessions, receipts and reports remain consistent.</p></article>
        <article className="data-panel"><h2>Using the application</h2><p>Open the relevant workspace section, confirm your location and register, then use the page actions to complete the task. Tables support search, filters, exports and row-level actions; selecting a row opens its edit view where available.</p><ol><li>Start from Overview and select the task area.</li><li>Use the primary green action to create or record information.</li><li>Review the confirmation message before leaving the page.</li></ol></article>
        <article className="data-panel help-usage-card"><h2>Visual usage guides</h2><p>Follow these quick visual guides for the most common workflows.</p><div className="help-usage-grid"><figure><img src="/help/guide-inventory.svg" alt="Visual guide for filtering stock movement history" /><figcaption>Filter and review stock movements</figcaption></figure><figure><img src="/help/guide-pos.svg" alt="Visual guide for adding items and completing a point of sale sale" /><figcaption>Add items and complete a sale</figcaption></figure></div></article>
      </div>
      <section className="help-manual-panel data-panel"><div className="panel-title-row"><div><p className="eyebrow">Complete reference</p><h2>Full and detailed user manual</h2><p>Everything from setup and roles to inventory, sales, reports, expenses, warehouses, troubleshooting and technical operations.</p></div><a className="button-primary compact-action" href="/help/manual.pdf" download>Download PDF manual</a></div><div className="manual-content">{manual ? renderManual(manual) : <p>Unable to load manual content. Please download the PDF manual using the button above.</p>}</div></section>
    </WorkspaceShell>
  );
}
