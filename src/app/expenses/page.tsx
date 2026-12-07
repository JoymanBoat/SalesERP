import { randomUUID } from "node:crypto";
import { MembershipRole, Prisma } from "@prisma/client";
import Link from "next/link";

import { ExpenseForm, ExpenseVoidForm } from "@/components/expense-forms";
import { WorkspaceShell } from "@/components/workspace-shell";
import { isCalendarDate } from "@/lib/calendar-date";
import { formatGhanaCedis } from "@/lib/currency";
import { getPageCount, parsePage } from "@/lib/pagination";
import { businessDateInTimeZone } from "@/lib/pos";
import { prisma } from "@/lib/prisma";
import { getWorkspace } from "@/lib/workspace";

const roles = [MembershipRole.OWNER, MembershipRole.MANAGER, MembershipRole.ACCOUNTANT];

export default async function ExpensesPage({ searchParams }: { searchParams: Promise<{ from?: string; to?: string; page?: string }> }) {
  const { session, membership, organization, store } = await getWorkspace({ allowedRoles: roles, operation: "view" });
  const { from, to, page: rawPage } = await searchParams;
  if ((from && !isCalendarDate(from)) || (to && !isCalendarDate(to)) || (from && to && from > to)) {
    return <main><p role="alert">Enter a valid date range.</p><Link href="/expenses">Return to expenses</Link></main>;
  }
  const date = { ...(from ? { gte: new Date(`${from}T00:00:00.000Z`) } : {}), ...(to ? { lte: new Date(`${to}T00:00:00.000Z`) } : {}) };
  const where: Prisma.ExpenseWhereInput = { organizationId: organization.id, storeId: store.id, date };
  const [count, totals, categories, availableCategories] = await Promise.all([
    prisma.expense.count({ where }),
    prisma.expense.aggregate({ where: { ...where, voidedAt: null }, _sum: { amount: true } }),
    prisma.expense.groupBy({ by: ["category"], where: { ...where, voidedAt: null }, _sum: { amount: true }, orderBy: { category: "asc" } }),
    prisma.expenseCategory.findMany({ where: { organizationId: organization.id }, orderBy: { name: "asc" }, select: { name: true } }),
  ]);
  const pageCount = getPageCount(count, 20);
  const page = Math.min(parsePage(rawPage), pageCount);
  const expenses = await prisma.expense.findMany({
    where, orderBy: [{ date: "desc" }, { id: "desc" }], skip: (page - 1) * 20, take: 20,
    select: { id: true, revision: true, date: true, description: true, category: true, amount: true, note: true, receiptType: true, voidedAt: true },
  });
  const today = businessDateInTimeZone(new Date(), organization.timezone);
  const href = (target: number) => {
    const params = new URLSearchParams();
    if (from) params.set("from", from);
    if (to) params.set("to", to);
    if (target > 1) params.set("page", String(target));
    return `/expenses${params.size ? `?${params}` : ""}`;
  };
  return <WorkspaceShell activeSection="expenses" membershipId={membership.id} organizationId={organization.id} organizationName={organization.name} storeId={store.id} storeName={store.name} currency={organization.currency} userName={session.user.name ?? session.user.email ?? "User"} role={membership.role}>
    <header className="workspace-header"><div><p className="breadcrumbs">Workspace / Expenses</p><h1>Expenses</h1><p className="header-note">Record and review expenses for {store.name}.</p></div></header>
    <section className="data-panel"><div className="panel-title-row"><div><h2>Record an expense</h2><p>Expenses are separate from supplier invoices and sales reports.</p></div></div>{availableCategories.length === 0 && <p className="settings-empty-note">Add a category in <Link href="/settings/expense-categories">expense category settings</Link> before recording an expense.</p>}<ExpenseForm storeId={store.id} requestKey={randomUUID()} today={today} categories={availableCategories.map(({ name }) => name)} /></section>
    <section className="data-panel movement-panel">
      <div className="panel-title-row"><div><h2>Expense report</h2><p>Totals exclude voided expenses and apply to the selected location.</p></div><strong>{formatGhanaCedis(totals._sum.amount?.toString() ?? "0")}</strong></div>
      <form className="search-form" method="get"><label>From<input type="date" name="from" defaultValue={from} /></label><label>To<input type="date" name="to" defaultValue={to} /></label><button className="button-quiet" type="submit">Apply</button><Link href="/expenses">Clear</Link></form>
      {categories.map((category) => <p key={category.category}>{category.category}: {formatGhanaCedis(category._sum.amount?.toString() ?? "0")}</p>)}
      <div className="movement-list">
        {expenses.map((expense) => <article className="movement-item" key={expense.id}><div>
          <strong>{expense.description} · {formatGhanaCedis(expense.amount.toString())}{expense.voidedAt ? " · VOIDED" : ""}</strong>
          <span>{expense.date.toISOString().slice(0, 10)} · {expense.category}{expense.note ? ` · ${expense.note}` : ""}</span>
          {expense.receiptType && <a href={`/expenses/${expense.id}/receipt?workspaceOrganizationId=${encodeURIComponent(organization.id)}&storeId=${encodeURIComponent(store.id)}`}>Download receipt</a>}
          {!expense.voidedAt && <>
            <details><summary>Edit expense</summary><ExpenseForm storeId={store.id} requestKey={randomUUID()} today={today} categories={availableCategories.map(({ name }) => name)} expense={{ ...expense, date: expense.date.toISOString().slice(0, 10), amount: expense.amount.toString(), note: expense.note ?? "", hasReceipt: Boolean(expense.receiptType) }} /></details>
            <details><summary>Void expense</summary><ExpenseVoidForm expenseId={expense.id} revision={expense.revision} storeId={store.id} /></details>
          </>}
        </div></article>)}
        {expenses.length === 0 && <p className="movement-empty">No expenses for this location and date range.</p>}
      </div>
      {pageCount > 1 && <nav className="customer-directory-pagination" aria-label="Expense pages">{page > 1 && <Link href={href(page - 1)}>Previous</Link>}<span>Page {page} of {pageCount}</span>{page < pageCount && <Link href={href(page + 1)}>Next</Link>}</nav>}
    </section>
  </WorkspaceShell>;
}
