import { beforeEach, describe, expect, it, vi } from "vitest";

const mocks = vi.hoisted(() => ({
  workspace: vi.fn(),
  transaction: vi.fn(),
  findOwner: vi.fn(),
  upsert: vi.fn(),
  audit: vi.fn(),
  revalidate: vi.fn(),
}));
vi.mock("@/lib/prisma", () => ({ prisma: { $transaction: mocks.transaction } }));
vi.mock("@/lib/workspace", () => ({ getMutationWorkspace: mocks.workspace }));
vi.mock("next/cache", () => ({ revalidatePath: mocks.revalidate }));

import { MembershipRole } from "@prisma/client";
import { savePackagingType } from "./actions";

const previous = { status: "idle" as const, message: "" };
function form(kind: string, name: string, enabled: string) {
  const data = new FormData();
  data.set("kind", kind);
  data.set("name", name);
  data.set("enabled", enabled);
  return data;
}

describe("packaging type settings", () => {
  beforeEach(() => {
    vi.clearAllMocks();
    mocks.workspace.mockResolvedValue({ organization: { id: "org-1" }, membership: { role: MembershipRole.OWNER, userId: "user-1" } });
    mocks.findOwner.mockResolvedValue({ id: "member-1" });
    mocks.upsert.mockResolvedValue({ id: "option-1" });
    mocks.transaction.mockImplementation(async (callback) => callback({
      organizationMembership: { findFirst: mocks.findOwner },
      packagingType: { upsert: mocks.upsert },
      auditLog: { create: mocks.audit },
    }));
  });

  it("stores normalized custom types in the current organization and audits changes", async () => {
    expect((await savePackagingType(previous, form("PACKAGE", "  Hamper ", "true"))).status).toBe("success");
    expect(mocks.upsert).toHaveBeenCalledWith({
      where: { organizationId_kind_name: { organizationId: "org-1", kind: "PACKAGE", name: "hamper" } },
      create: { organizationId: "org-1", kind: "PACKAGE", name: "hamper", enabled: true },
      update: { enabled: true },
    });
    expect(mocks.audit).toHaveBeenCalledWith(expect.objectContaining({ data: expect.objectContaining({ action: "packaging_type.enabled" }) }));
  });

  it("disables a standard choice without modifying product labels", async () => {
    expect((await savePackagingType(previous, form("UNIT", "bottle", "false"))).status).toBe("success");
    expect(mocks.upsert).toHaveBeenCalledWith(expect.objectContaining({ update: { enabled: false } }));
    expect(mocks.audit).toHaveBeenCalledWith(expect.objectContaining({ data: expect.objectContaining({ action: "packaging_type.disabled" }) }));
  });

  it("rejects invalid input and non-owner changes", async () => {
    expect((await savePackagingType(previous, form("OTHER", "box", "true"))).status).toBe("error");
    expect(mocks.transaction).not.toHaveBeenCalled();
    mocks.workspace.mockResolvedValue({ organization: { id: "org-1" }, membership: { role: MembershipRole.MANAGER, userId: "user-1" } });
    expect((await savePackagingType(previous, form("PACKAGE", "box", "false"))).status).toBe("error");
    expect(mocks.transaction).not.toHaveBeenCalled();
  });
});
