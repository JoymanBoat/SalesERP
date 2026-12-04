import { OrderStatus } from "@prisma/client";
import { notFound } from "next/navigation";

import { formatGhanaCedis } from "@/lib/currency";
import { formatQuantityBreakdown } from "@/lib/packaging";
import { ReceiptCompanyInfo } from "@/components/receipt-company-info";
import { prisma } from "@/lib/prisma";
import { readReceiptToken } from "@/lib/receipt-link";
import { organizationCanUseFeature } from "@/lib/subscription-access";

export const dynamic = "force-dynamic";
export const metadata = { title: "Sale receipt — OmniPOS", robots: { index: false, follow: false } };

export default async function SharedReceipt({ params }: { params: Promise<{ token: string }> }) {
  const { token } = await params;
  const secret = process.env.AUTH_SECRET ?? process.env.NEXTAUTH_SECRET;
  const receipt = secret && secret.length >= 32 ? readReceiptToken(token, secret) : null;
  if (!receipt) notFound();

  const order = await prisma.order.findFirst({
    where: { id: receipt.orderId, status: { in: [OrderStatus.PAID, OrderStatus.PARTIALLY_REFUNDED, OrderStatus.REFUNDED] } },
    select: {
      organizationId: true, number: true, status: true, createdAt: true, subtotal: true, discountTotal: true, taxTotal: true, total: true,
      taxComponentsRecorded: true, taxRate: true, vatRate: true, nhilRate: true, getfundRate: true,
      vatTotal: true, nhilTotal: true, getfundTotal: true,
      customTaxes: { orderBy: { id: "asc" }, select: { id: true, name: true, rate: true, amount: true } },
      organization: { select: { name: true, timezone: true } },
      store: { select: { name: true } },
      items: { orderBy: { id: "asc" }, select: { id: true, productName: true, quantity: true, unitPrice: true, lineTotal: true, packages: true, looseUnits: true, packageUnitName: true, baseUnitName: true, appliedTierMin: true, appliedTierPrice: true } },
      refunds: { select: { amount: true } },
    },
  });
  if (!order) notFound();
  if (!(await organizationCanUseFeature(prisma, order.organizationId, "pos", "view"))) notFound();
  const profile = await prisma.organizationProfile.findUnique({ where: { organizationId: order.organizationId } });
  const date = new Intl.DateTimeFormat("en-GH", { dateStyle: "medium", timeStyle: "short", timeZone: order.organization.timezone }).format(order.createdAt);
  const money = (value: { toString(): string }) => formatGhanaCedis(value.toString());

  return (
    <main className="shared-receipt-page">
      <article className="data-panel pos-receipt shared-receipt">
        <div className="receipt-business"><ReceiptCompanyInfo name={order.organization.name} profile={profile} /><p>{order.store.name} · {date}</p><strong>Receipt · Sale #{order.number}</strong><span>{order.status.replaceAll("_", " ")}</span></div>
        <div className="shared-receipt-items">
          {order.items.map((item) => <div key={item.id}><span>{item.productName}<small>{item.packages === null || item.looseUnits === null ? item.quantity : formatQuantityBreakdown(item.packages, item.looseUnits, item.packageUnitName, item.baseUnitName ?? "unit")}{item.appliedTierMin !== null && item.appliedTierPrice ? ` · ${item.appliedTierMin}+ ${item.packageUnitName ?? "packages"} at ${money(item.appliedTierPrice)} each` : ""}</small></span><strong>{money(item.lineTotal)}</strong></div>)}
        </div>
        <dl className="receipt-totals">
          <div><dt>Subtotal</dt><dd>{money(order.subtotal)}</dd></div>
          <div><dt>Discount</dt><dd>−{money(order.discountTotal)}</dd></div>
          {order.taxComponentsRecorded ? (
            <>
              <div><dt>VAT ({order.vatRate.toString()}%)</dt><dd>{money(order.vatTotal)}</dd></div>
              <div><dt>NHIL ({order.nhilRate.toString()}%)</dt><dd>{money(order.nhilTotal)}</dd></div>
              <div><dt>GETFund ({order.getfundRate.toString()}%)</dt><dd>{money(order.getfundTotal)}</dd></div>
              {order.customTaxes.map((tax) => <div key={tax.id}><dt>{tax.name} ({tax.rate.toString()}%)</dt><dd>{money(tax.amount)}</dd></div>)}
              <div><dt>Total tax</dt><dd>{money(order.taxTotal)}</dd></div>
            </>
          ) : (
            <div><dt>Tax ({order.taxRate.toString()}%, combined)</dt><dd>{money(order.taxTotal)}</dd></div>
          )}
          <div className="receipt-grand-total"><dt>Total</dt><dd>{money(order.total)}</dd></div>
          {order.refunds.map((refund, index) => <div key={index}><dt>Refund</dt><dd>{money(refund.amount)}</dd></div>)}
        </dl>
        <footer className="receipt-footer">Thank you for shopping with {order.organization.name}.</footer>
      </article>
    </main>
  );
}
