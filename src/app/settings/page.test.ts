import { MembershipRole, Prisma, TaxComponent } from "@prisma/client";
import { renderToStaticMarkup } from "react-dom/server";
import { beforeEach, describe, expect, it, vi } from "vitest";

const { getWorkspace, findCategories, findTaxRates, taxForm } = vi.hoisted(() => ({
  getWorkspace: vi.fn(),
  findCategories: vi.fn(),
  findTaxRates: vi.fn(),
  taxForm: vi.fn(),
}));

vi.mock("@/lib/workspace", () => ({ getWorkspace }));
vi.mock("@/lib/prisma", () => ({
  prisma: {
    category: { findMany: findCategories },
    taxRateSetting: { findMany: findTaxRates },
    customTaxSetting: { findMany: vi.fn().mockResolvedValue([]) },
  },
}));
vi.mock("@/components/workspace-shell", () => ({
  WorkspaceShell: ({ children }: { children: React.ReactNode }) => children,
}));
vi.mock("@/components/category-management", async () => {
  const { createElement } = await import("react");
  return { CategoryManagement: () => createElement("div", null, "Category management") };
});
vi.mock("@/components/pos-settings-form", async () => {
  const { createElement } = await import("react");
  return { PosSettingsForm: (props: unknown) => {
    taxForm(props);
    return createElement("div", null, "Tax controls");
  } };
});

import SettingsPage from "./page";
import TaxSettingsPage from "./taxes/page";
import CategorySettingsPage from "./categories/page";

describe("Settings page", () => {
  beforeEach(() => {
    vi.clearAllMocks();
    findCategories.mockResolvedValue([{ id: "cat-1", name: "Drinks" }]);
    findTaxRates.mockResolvedValue([
      { component: TaxComponent.VAT, rate: new Prisma.Decimal("15"), effectiveFrom: new Date("2020-01-01T00:00:00Z") },
      { component: TaxComponent.VAT, rate: new Prisma.Decimal("20"), effectiveFrom: new Date("2999-01-01T00:00:00Z") },
    ]);
  });

  function workspace(role: MembershipRole) {
    return {
      session: { user: { name: "Test" } },
      membership: { id: "membership-1", role },
      organization: { id: "org-1", name: "Shop", timezone: "Africa/Accra", currency: "GHS" },
      store: { id: "store-1", name: "Main" },
    };
  }

  it("shows owners links to separate settings pages", async () => {
    getWorkspace.mockResolvedValue(workspace(MembershipRole.OWNER));
    const markup = renderToStaticMarkup(await SettingsPage());
    expect(getWorkspace).toHaveBeenCalledWith({
      allowedRoles: [MembershipRole.OWNER, MembershipRole.MANAGER, MembershipRole.ACCOUNTANT],
      operation: "view",
    });
    expect(markup).toContain('href="/settings/company"');
    expect(markup).toContain('href="/settings/taxes"');
    expect(markup).toContain('href="/settings/categories"');
    expect(markup).toContain('href="/settings/expense-categories"');
    expect(findTaxRates).not.toHaveBeenCalled();
    expect(findCategories).not.toHaveBeenCalled();
  });

  it("shows managers tax and expense settings", async () => {
    getWorkspace.mockResolvedValue(workspace(MembershipRole.MANAGER));
    const markup = renderToStaticMarkup(await SettingsPage());
    expect(markup).toContain('href="/settings/taxes"');
    expect(markup).toContain('href="/settings/expense-categories"');
    expect(markup).not.toContain('href="/settings/company"');
    expect(markup).not.toContain('href="/settings/categories"');
    expect(findCategories).not.toHaveBeenCalled();
  });

  it("shows accountants expense categories but not POS settings", async () => {
    getWorkspace.mockResolvedValue(workspace(MembershipRole.ACCOUNTANT));
    const markup = renderToStaticMarkup(await SettingsPage());
    expect(markup).toContain('href="/settings/expense-categories"');
    expect(markup).not.toContain('href="/settings/taxes"');
    expect(markup).not.toContain('href="/settings/company"');
    expect(markup).not.toContain('href="/settings/categories"');
  });

  it("keeps effective tax rates and history on the tax page for owners and managers", async () => {
    getWorkspace.mockResolvedValue(workspace(MembershipRole.MANAGER));
    const markup = renderToStaticMarkup(await TaxSettingsPage());
    expect(getWorkspace).toHaveBeenCalledWith({ allowedRoles: [MembershipRole.OWNER, MembershipRole.MANAGER], feature: "pos", operation: "view" });
    expect(markup).toContain("Tax controls");
    expect(taxForm).toHaveBeenCalledWith(expect.objectContaining({
      rates: { vat: "15.00", nhil: "0.00", getfund: "0.00" },
      history: expect.arrayContaining([expect.objectContaining({ component: "VAT", rate: "20.00", effectiveFrom: "2999-01-01" })]),
    }));
    expect(findTaxRates).toHaveBeenCalledWith(expect.objectContaining({ where: { organizationId: "org-1" } }));
  });

  it("requires owner access and fetches only the current organization's categories", async () => {
    getWorkspace.mockResolvedValue(workspace(MembershipRole.OWNER));
    const markup = renderToStaticMarkup(await CategorySettingsPage());
    expect(getWorkspace).toHaveBeenCalledWith({ allowedRoles: [MembershipRole.OWNER], feature: "pos", operation: "view" });
    expect(markup).toContain("Category management");
    expect(findCategories).toHaveBeenCalledWith(expect.objectContaining({ where: { organizationId: "org-1" } }));
  });
});
