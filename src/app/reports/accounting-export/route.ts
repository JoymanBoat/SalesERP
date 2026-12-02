import { OrderStatus, PaymentMethod, PaymentStatus, Prisma } from "@prisma/client";

import { buildSalesAccountingRows, parseReportDateRange, parseReportPeriod, toCsvCell } from "@/lib/reporting";
import { canManageSupplierInvoices } from "@/lib/permissions";
import { getWorkspace } from "@/lib/workspace";
import { prisma } from "@/lib/prisma";

export async function GET(request: Request) {
  const workspaceOrganizationId = new URL(request.url).searchParams.get("workspaceOrganizationId");
  const { organization, store, membership } = await getWorkspace({
    feature: "reports",
    ...(workspaceOrganizationId !== null ? { organizationId: workspaceOrganizationId } : {}),
    operation: "view",
  });
  if (!canManageSupplierInvoices(membership.role)) {
    return new Response("Accounting exports are available to owners, managers, and accountants.", {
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
        subtotal: true,
        discountTotal: true,
        taxTotal: true,
        total: true,
        payments: {
          where: { createdAt: dateFilter, status: { in: paymentStatuses } },
          select: { method: true, amount: true, createdAt: true },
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
        cashRefundAmount: true,
        order: { select: { number: true } },
      },
    }),
  ]);
  const sales = orders.flatMap((order) => {
    const datedPayments = order.payments.filter((payment) => payment.createdAt >= since && (range ? payment.createdAt < range.end : payment.createdAt <= now));
    if (!datedPayments.length) return [];
    return [{
      date: datedPayments[0].createdAt,
      number: order.number,
      subtotal: order.subtotal,
      discount: order.discountTotal,
      tax: order.taxTotal,
      total: order.total,
      cash: datedPayments.filter((payment) => payment.method === PaymentMethod.CASH)
        .reduce((sum, payment) => sum.plus(payment.amount), new Prisma.Decimal(0)),
      giftCard: datedPayments.filter((payment) => payment.method === PaymentMethod.GIFT_CARD)
        .reduce((sum, payment) => sum.plus(payment.amount), new Prisma.Decimal(0)),
    }];
  });
  const rows = buildSalesAccountingRows(
    sales,
    refunds.map((refund) => ({
      date: refund.createdAt,
      number: refund.order.number,
      amount: refund.amount,
      cashRefundAmount: refund.cashRefundAmount,
    })),
    organization.currency,
  );
  const csv = `\uFEFF${rows.map((row) => row.map(toCsvCell).join(",")).join("\r\n")}\r\n`;

  return new Response(csv, {
    headers: {
      "Content-Type": "text/csv; charset=utf-8",
      "Content-Disposition": `attachment; filename="sales-accounting-${range ? `${range.from}-to-${range.to}` : `${days}-days`}.csv"`,
      "Cache-Control": "private, no-store",
    },
  });
}
