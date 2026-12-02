import { MembershipRole, PurchaseOrderStatus } from "@prisma/client";
import { renderToStaticMarkup } from "react-dom/server";
import { beforeEach, describe, expect, it, vi } from "vitest";

const mocks = vi.hoisted(() => ({ workspace: vi.fn(), count: vi.fn(), orders: vi.fn() }));
vi.mock("@/lib/workspace", () => ({ getWorkspace: mocks.workspace }));
vi.mock("@/lib/prisma", () => ({
  prisma: { purchaseOrder: { count: mocks.count, findMany: mocks.orders } },
}));
vi.mock("@/components/workspace-shell", () => ({
  WorkspaceShell: ({ children }: { children: React.ReactNode }) => children,
}));
vi.mock("@/app/purchasing/actions", () => ({ receivePurchaseOrder: vi.fn() }));

import WarehouseReceivingPage from "./page";

describe("warehouse supplier receiving", () => {
  beforeEach(() => {
    vi.clearAllMocks();
    mocks.workspace.mockResolvedValue({
      session: { user: { name: "Staff" } },
      membership: { id: "membership", role: MembershipRole.WAREHOUSE_STAFF },
      organization: { id: "org", name: "Business", currency: "GHS" },
      store: { id: "warehouse", name: "Warehouse" },
    });
    mocks.count.mockResolvedValue(1);
    mocks.orders.mockResolvedValue([{
      id: "order", number: 12, supplier: { businessName: "Supplier" },
      items: [{ id: "item", productName: "Soap", sku: "SOAP", orderedQuantity: 5, receivedQuantity: 2 }],
    }]);
  });

  it("only requests open orders for the active warehouse and displays receipt quantities", async () => {
    const markup = renderToStaticMarkup(await WarehouseReceivingPage({ searchParams: Promise.resolve({}) }));
    expect(mocks.workspace).toHaveBeenCalledWith({
      allowedRoles: [MembershipRole.WAREHOUSE_STAFF], allowWarehouseStaff: true, feature: "purchasing", operation: "view",
    });
    expect(mocks.orders).toHaveBeenCalledWith(expect.objectContaining({
      where: {
        organizationId: "org", storeId: "warehouse",
        status: { in: [PurchaseOrderStatus.ORDERED, PurchaseOrderStatus.PARTIALLY_RECEIVED] },
      },
    }));
    expect(markup).toContain("PO #12");
    expect(markup).toContain("2/5 received");
    expect(markup).toContain('name="workspaceStoreId" value="warehouse"');
    expect(markup).not.toContain("Invoice");
  });

  it("paginates open purchase orders", async () => {
    mocks.count.mockResolvedValue(21);
    const markup = renderToStaticMarkup(await WarehouseReceivingPage({ searchParams: Promise.resolve({ page: "2" }) }));
    expect(mocks.orders).toHaveBeenCalledWith(expect.objectContaining({ skip: 20, take: 20 }));
    expect(markup).toContain("Page 2 of 2");
  });
});
