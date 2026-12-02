import { beforeEach, describe, expect, it, vi } from "vitest";

const mocks = vi.hoisted(() => ({ workspace: vi.fn(), transaction: vi.fn(), query: vi.fn(), owner: vi.fn(), subscription: vi.fn(), count: vi.fn(), create: vi.fn(), findStore: vi.fn(), update: vi.fn(), pendingStockRequest: vi.fn() }));
vi.mock("@/lib/prisma", () => ({ prisma: { $transaction: mocks.transaction } }));
vi.mock("@/lib/workspace", () => ({
  getWorkspace: mocks.workspace,
  getMutationWorkspace: (_formData: FormData, options: unknown) => mocks.workspace(options),
}));
vi.mock("next/cache", () => ({ revalidatePath: vi.fn() }));
vi.mock("next/headers", () => ({ cookies: vi.fn() }));
vi.mock("next/navigation", () => ({ redirect: vi.fn() }));

import { createStore, setStoreActive } from "./actions";

const previous = { status: "idle" as const, message: "" };
const storeId = "clh1p2s3t0000qwertyuiopas";

describe("store subscription capacity", () => {
  beforeEach(() => {
    vi.clearAllMocks();
    mocks.workspace.mockResolvedValue({ organization: { id: "org" }, membership: { role: "OWNER", userId: "owner" } });
    mocks.owner.mockResolvedValue({ id: "membership" });
    mocks.subscription.mockResolvedValue({
      kind: "PAID", expiresAt: new Date("2099-01-01"), packageId: "starter",
      package: { id: "starter", name: "Starter", features: ["pos"], maxStores: 1, maxWarehouses: 1, maxStaff: 2 },
    });
    mocks.count.mockResolvedValue(1);
    mocks.findStore.mockResolvedValue({ id: storeId, name: "Other", active: false, type: "SHOP" });
    mocks.query.mockResolvedValue([]);
    mocks.pendingStockRequest.mockResolvedValue(null);
    mocks.transaction.mockImplementation((fn) => fn({
      $queryRaw: mocks.query,
      organizationMembership: { findFirst: mocks.owner },
      organizationSubscription: { findUnique: mocks.subscription },
      store: { count: mocks.count, create: mocks.create, findFirst: mocks.findStore, update: mocks.update },
      stockApprovalRequest: { findFirst: mocks.pendingStockRequest },
    }));
  });

  it("blocks store creation at the limit after taking the organization lock", async () => {
    const form = new FormData();
    form.set("name", "New store");
    form.set("code", "NEW");
    form.set("type", "SHOP");
    const result = await createStore(previous, form);
    expect(result).toMatchObject({ status: "error", message: expect.stringContaining("active store limit") });
    expect(mocks.query).toHaveBeenCalled();
    expect(mocks.create).not.toHaveBeenCalled();
  });

  it("blocks reactivation at the limit", async () => {
    const form = new FormData();
    form.set("storeId", storeId);
    form.set("active", "true");
    const result = await setStoreActive(previous, form);
    expect(result).toMatchObject({ status: "error", message: expect.stringContaining("active store limit") });
    expect(mocks.update).not.toHaveBeenCalled();
  });

  it("uses the separate warehouse limit when creating or reactivating a warehouse", async () => {
    const form = new FormData();
    form.set("name", "Warehouse");
    form.set("code", "WH");
    form.set("type", "WAREHOUSE");
    expect(await createStore(previous, form)).toMatchObject({ status: "error", message: expect.stringContaining("warehouse limit") });
    expect(mocks.count).toHaveBeenCalledWith({ where: { organizationId: "org", active: true, type: "WAREHOUSE" } });
    mocks.findStore.mockResolvedValue({ id: storeId, name: "Warehouse", active: false, type: "WAREHOUSE" });
    const status = new FormData();
    status.set("storeId", storeId);
    status.set("active", "true");
    expect(await setStoreActive(previous, status)).toMatchObject({ status: "error", message: expect.stringContaining("warehouse limit") });
    expect(mocks.update).not.toHaveBeenCalled();
  });

  it("prevents deactivation while a transfer remains in transit", async () => {
    mocks.findStore.mockResolvedValue({ id: storeId, name: "Warehouse", active: true, type: "WAREHOUSE" });
    mocks.query.mockResolvedValueOnce([]).mockResolvedValueOnce([]).mockResolvedValueOnce([{ id: "shipment" }]);
    const form = new FormData();
    form.set("storeId", storeId);
    form.set("active", "false");
    expect(await setStoreActive(previous, form)).toMatchObject({ status: "error", message: expect.stringContaining("in-transit") });
    expect(mocks.update).not.toHaveBeenCalled();
  });

  it("prevents deactivation while a stock request awaits a decision", async () => {
    mocks.findStore.mockResolvedValue({ id: storeId, name: "Warehouse", active: true, type: "WAREHOUSE" });
    mocks.pendingStockRequest.mockResolvedValue({ id: "request" });
    const form = new FormData();
    form.set("storeId", storeId);
    form.set("active", "false");
    expect(await setStoreActive(previous, form)).toMatchObject({ status: "error", message: expect.stringContaining("pending stock requests") });
    expect(mocks.update).not.toHaveBeenCalled();
  });
});
