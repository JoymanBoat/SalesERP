import { buildSalesTrendQuery, parseReportDateRange, parseReportPeriod, toCsvCell, type SalesTrendBucket } from "@/lib/reporting";
import { getWorkspace } from "@/lib/workspace";
import { prisma } from "@/lib/prisma";

export async function GET(request: Request) {
  const searchParams = new URL(request.url).searchParams;
  const workspaceOrganizationId = searchParams.get("workspaceOrganizationId");
  const { organization, store } = await getWorkspace({
    feature: "reports",
    ...(workspaceOrganizationId !== null ? { organizationId: workspaceOrganizationId } : {}),
    operation: "view",
  });
  const days = parseReportPeriod(searchParams.get("days") ?? undefined);
  const from = searchParams.get("from") ?? undefined;
  const to = searchParams.get("to") ?? undefined;
  const range = from || to ? parseReportDateRange(from, to, organization.timezone) : null;
  if (range && "error" in range) return new Response(range.error, { status: 400 });
  const currentTime = new Date();
  const now = range ? new Date(range.end.getTime() - 1) : currentTime;
  const since = range?.start ?? new Date(currentTime.getTime() - days * 24 * 60 * 60 * 1000);
  const trendDays = range ? Math.round((Date.parse(`${range.to}T00:00:00Z`) - Date.parse(`${range.from}T00:00:00Z`)) / 86400000) + 1 : days;
  const trend = await prisma.$queryRaw<SalesTrendBucket[]>(buildSalesTrendQuery({
    organizationId: organization.id,
    storeId: store.id,
    timezone: organization.timezone,
    since,
    now,
    days: trendDays,
    end: range?.end,
  }));
  const rows = [
    ["Period", `Net sales (${organization.currency})`, "Paid orders"],
    ...trend.map((item) => [item.period, item.revenue.toString(), item.orderCount.toString()]),
  ];
  const csv = `\uFEFF${rows.map((row) => row.map(toCsvCell).join(",")).join("\r\n")}\r\n`;

  return new Response(csv, {
    headers: {
      "Content-Type": "text/csv; charset=utf-8",
      "Content-Disposition": `attachment; filename="sales-trend-${range ? `${range.from}-to-${range.to}` : `${days}-days`}.csv"`,
      "Cache-Control": "private, no-store",
    },
  });
}
