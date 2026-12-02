import { MembershipRole, OrderStatus, Prisma } from "@prisma/client";
import { renderToStaticMarkup } from "react-dom/server";
import { beforeEach, describe, expect, it, vi } from "vitest";

const mocks = vi.hoisted(() => ({
  workspace: vi.fn(),
  orderAggregate: vi.fn(),
  orderCount: vi.fn(),
  orderGroupBy: vi.fn(),
  orderFindMany: vi.fn(),
  refundAggregate: vi.fn(),
  paymentGroupBy: vi.fn(),
  queryRaw: vi.fn(),
}));

vi.mock("@/lib/workspace", () => ({ getWorkspace: mocks.workspace }));
vi.mock("@/components/workspace-shell", () => ({
  WorkspaceShell: ({ children }: { children: React.ReactNode }) => children,
}));
vi.mock("@/lib/prisma", () => ({
  prisma: {
    order: { aggregate: mocks.orderAggregate, count: mocks.orderCount, groupBy: mocks.orderGroupBy, findMany: mocks.orderFindMany },
    refund: { aggregate: mocks.refundAggregate },
    payment: { groupBy: mocks.paymentGroupBy },
    $queryRaw: mocks.queryRaw,
  },
}));

import ReportsPage from "./page";

describe("reports date range", () => {
  beforeEach(() => {
    vi.clearAllMocks();
    mocks.workspace.mockResolvedValue({
      session: { user: { name: "Owner" } },
      membership: { id: "membership", role: MembershipRole.CASHIER },
      organization: { id: "org", name: "Shop", timezone: "Africa/Accra", currency: "GHS" },
      store: { id: "store", name: "Main" },
    });
    mocks.orderAggregate.mockResolvedValue({ _sum: { total: new Prisma.Decimal(20) }, _count: { _all: 1 } });
    mocks.refundAggregate.mockResolvedValue({ _sum: { amount: new Prisma.Decimal(0) } });
    mocks.orderCount.mockResolvedValue(1);
    mocks.orderGroupBy.mockResolvedValue([]);
    mocks.paymentGroupBy.mockResolvedValue([]);
    mocks.queryRaw.mockResolvedValue([]);
    mocks.orderFindMany.mockResolvedValue([{
      id: "order", number: 42, createdAt: new Date("2026-11-02T10:00:00Z"),
      status: OrderStatus.PAID, total: new Prisma.Decimal(20),
    }]);
  });

  it("filters and displays transactions and export links for the chosen dates", async () => {
    const markup = renderToStaticMarkup(await ReportsPage({
      searchParams: Promise.resolve({ from: "2026-11-01", to: "2026-11-02" }),
    }));
    expect(markup).toContain("Transactions");
    expect(markup).toContain("#42");
    expect(markup).toContain("from=2026-11-01&amp;to=2026-11-02");
    expect(mocks.orderFindMany.mock.calls[0][0].where.createdAt).toEqual({
      gte: new Date("2026-11-01T00:00:00Z"), lt: new Date("2026-11-03T00:00:00Z"),
    });
  });

  it("shows an error instead of querying for an invalid range", async () => {
    const markup = renderToStaticMarkup(await ReportsPage({
      searchParams: Promise.resolve({ from: "2026-11-03", to: "2026-11-01" }),
    }));
    expect(markup).toContain("Enter a valid start and end date");
    expect(mocks.orderFindMany).not.toHaveBeenCalled();
  });
});
