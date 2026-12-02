import { MembershipRole, Prisma } from "@prisma/client";
import { beforeEach, describe, expect, it, vi } from "vitest";

const { transaction, workspace, history, custom, create, update, audit, lock } = vi.hoisted(() => ({
  transaction: vi.fn(), workspace: vi.fn(), history: vi.fn(), custom: vi.fn(), create: vi.fn(), update: vi.fn(), audit: vi.fn(), lock: vi.fn(),
}));
vi.mock("@/lib/prisma", () => ({ prisma: { $transaction: transaction } }));
vi.mock("@/lib/workspace", () => ({ getMutationWorkspace: workspace }));
vi.mock("next/cache", () => ({ revalidatePath: vi.fn() }));
import { createCustomTax, endCustomTax } from "./actions";

const idle = { status: "idle" as const, message: "" };
const id = "clh1p2s3t0000qwertyuiopas";
function form(values: Record<string, string>) {
  const data = new FormData();
  for (const [key, value] of Object.entries(values)) data.set(key, value);
  return data;
}

describe("custom tax settings", () => {
  beforeEach(() => {
    vi.clearAllMocks();
    workspace.mockResolvedValue({ organization: { id: "org-1" }, membership: { role: MembershipRole.MANAGER, userId: "user-1" } });
    history.mockResolvedValue([]);
    custom.mockResolvedValue([]);
    create.mockResolvedValue({ id });
    update.mockResolvedValue({ count: 1 });
    transaction.mockImplementation(async (callback) => callback({
      $queryRaw: lock, taxRateSetting: { findMany: history }, customTaxSetting: { findMany: custom, create, updateMany: update }, auditLog: { create: audit },
    }));
  });

  it("creates an organization-scoped dated tax and audits it", async () => {
    const result = await createCustomTax(idle, form({ name: " Levy ", rate: "2.50", effectiveFrom: "2026-11-18" }));
    expect(result.status).toBe("success");
    expect(create).toHaveBeenCalledWith({ data: expect.objectContaining({ organizationId: "org-1", name: "Levy", rate: "2.50" }) });
    expect(audit).toHaveBeenCalledWith({ data: expect.objectContaining({ organizationId: "org-1", action: "organization.custom_tax_created" }) });
  });

  it("rejects overlapping names and schedules that exceed the combined limit", async () => {
    custom.mockResolvedValueOnce([{ id, name: "Levy", rate: new Prisma.Decimal("2"), effectiveFrom: new Date("2026-01-01Z"), endsBefore: null }]);
    expect((await createCustomTax(idle, form({ name: "levy", rate: "1", effectiveFrom: "2026-11-18" }))).message).toContain("already applies");
    expect(create).not.toHaveBeenCalled();
    history.mockResolvedValue([{ component: "VAT", rate: new Prisma.Decimal("99"), effectiveFrom: new Date("2027-01-01Z") }]);
    expect((await createCustomTax(idle, form({ name: "Local", rate: "2", effectiveFrom: "2026-11-18" }))).message).toContain("100%");
    expect(audit).not.toHaveBeenCalled();
  });

  it("ends a tax on an exclusive date and prevents a backwards date", async () => {
    custom.mockResolvedValue([{ id, name: "Levy", rate: new Prisma.Decimal("2"), effectiveFrom: new Date("2026-11-18Z"), endsBefore: null }]);
    expect((await endCustomTax(idle, form({ id, endsBefore: "2026-11-17" }))).status).toBe("error");
    expect(update).not.toHaveBeenCalled();
    expect((await endCustomTax(idle, form({ id, endsBefore: "2026-11-18" }))).status).toBe("success");
    expect(update).toHaveBeenCalledWith({ where: { id, organizationId: "org-1" }, data: { endsBefore: new Date("2026-11-18T00:00:00Z") } });
  });

  it("rejects unauthorized users before modifying settings", async () => {
    workspace.mockResolvedValue({ organization: { id: "org-1" }, membership: { role: MembershipRole.CASHIER, userId: "user-1" } });
    expect((await createCustomTax(idle, form({ name: "Levy", rate: "2", effectiveFrom: "2026-11-18" }))).status).toBe("error");
    expect(transaction).not.toHaveBeenCalled();
  });
});
