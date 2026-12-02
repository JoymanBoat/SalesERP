import { OrderStatus, PaymentStatus } from "@prisma/client";

import { canManageSupplierInvoices } from "@/lib/permissions";
import { buildTaxSnapshotRows, parseReportDateRange, parseReportPeriod, toCsvCell } from "@/lib/reporting";
import { prisma } from "@/lib/prisma";
import { getWorkspace } from "@/lib/workspace";

export async function GET(request: Request) {
  const workspaceOrganizationId = new URL(request.url).searchParams.get("workspaceOrganizationId");
  const { organization, store, membership } = await getWorkspace({
    feature: "reports",
    ...(workspaceOrganizationId !== null ? { organizationId: workspaceOrganizationId } : {}),
    operation: "view",
  });
  if (!canManageSupplierInvoices(membership.role)) {
    return new Response("Tax snapshot exports are available to owners, managers, and accountants.", {
      status: 403,
      headers: { "Cache-Control": "private, no-store" },
    });
  }

  const searchParams = new URL(request.url).searchParams;
  const days = parseReportPeriod(searchParams.get("days") ?? undefined);
  const from = searchParams.get("from") ?? undefined;
  const to = searchParams.get("to") ?? undefined;
  const range = from || to ? parseReportDateRange(from, to, organization.timezone) : null;
  if (range && "error" in range) return new Response(range.error, { status: 400 });
  const currentTime = new Date();
  const now = range ? new Date(range.end.getTime() - 1) : currentTime;
  const since = range?.start ?? new Date(currentTime.getTime() - days * 24 * 60 * 60 * 1000);
  const dateFilter = range ? { gte: since, lt: range.end } : { gte: since, lte: now };
  const paymentStatuses = [PaymentStatus.SUCCEEDED, PaymentStatus.PARTIALLY_REFUNDED, PaymentStatus.REFUNDED];
  const [orders, refunds] = await Promise.all([
    prisma.order.findMany({
      where: {
        organizationId: organization.id,
        storeId: store.id,
        status: { in: [OrderStatus.PAID, OrderStatus.PARTIALLY_REFUNDED, OrderStatus.REFUNDED] },
        payments: { some: { createdAt: dateFilter, status: { in: paymentStatuses } } },
      },
      orderBy: [{ createdAt: "asc" }, { id: "asc" }],
      select: {
        number: true,
        taxRate: true,
        subtotal: true,
        discountTotal: true,
        taxTotal: true,
        total: true,
        taxComponentsRecorded: true,
        vatRate: true,
        vatTotal: true,
        nhilRate: true,
        nhilTotal: true,
        getfundRate: true,
        getfundTotal: true,
        customTaxes: { orderBy: { id: "asc" }, select: { name: true, rate: true, amount: true } },
        items: { select: { taxTreatment: true }, orderBy: { id: "asc" } },
        payments: {
          where: { createdAt: dateFilter, status: { in: paymentStatuses } },
          select: { createdAt: true },
          orderBy: [{ createdAt: "asc" }, { id: "asc" }],
        },
      },
    }),
    prisma.refund.findMany({
      where: {
        organizationId: organization.id,
        storeId: store.id,
        createdAt: dateFilter,
      },
      orderBy: [{ createdAt: "asc" }, { id: "asc" }],
      select: {
        createdAt: true,
        amount: true,
        order: { select: { number: true } },
      },
    }),
  ]);
  const sales = orders.flatMap((order) => {
    const payment = order.payments.find((entry) => entry.createdAt >= since && (range ? entry.createdAt < range.end : entry.createdAt <= now));
    return payment ? [{
      date: payment.createdAt,
      number: order.number,
      taxRate: order.taxRate,
      subtotal: order.subtotal,
      discount: order.discountTotal,
      tax: order.taxTotal,
      total: order.total,
      components: {
        recorded: order.taxComponentsRecorded,
        vatRate: order.vatRate,
        vat: order.vatTotal,
        nhilRate: order.nhilRate,
        nhil: order.nhilTotal,
        getfundRate: order.getfundRate,
        getfund: order.getfundTotal,
        treatments: order.items.map((item) => item.taxTreatment),
        customTaxes: order.customTaxes,
      },
    }] : [];
  });
  const rows = buildTaxSnapshotRows(
    sales,
    refunds.map((refund) => ({
      date: refund.createdAt,
      number: refund.order.number,
      amount: refund.amount,
    })),
    organization.currency,
  );
  const csv = `\uFEFF${rows.map((row) => row.map(toCsvCell).join(",")).join("\r\n")}\r\n`;

  return new Response(csv, {
    headers: {
      "Content-Type": "text/csv; charset=utf-8",
      "Content-Disposition": `attachment; filename="tax-snapshots-${range ? `${range.from}-to-${range.to}` : `${days}-days`}.csv"`,
      "Cache-Control": "private, no-store",
    },
  });
}
