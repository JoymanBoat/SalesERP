import { MembershipRole } from "@prisma/client";
import { beforeEach, describe, expect, it, vi } from "vitest";

const { transaction, workspace, owner, update, upsert, audit, revalidate } = vi.hoisted(() => ({
  transaction: vi.fn(), workspace: vi.fn(), owner: vi.fn(), update: vi.fn(), upsert: vi.fn(), audit: vi.fn(), revalidate: vi.fn(),
}));
vi.mock("@/lib/prisma", () => ({ prisma: { $transaction: transaction } }));
vi.mock("@/lib/workspace", () => ({ getMutationWorkspace: workspace }));
vi.mock("next/cache", () => ({ revalidatePath: revalidate }));

import { saveCompany } from "./actions";

const idle = { status: "idle" as const, message: "" };
function form() {
  const data = new FormData();
  for (const [key, value] of Object.entries({ name: " Shop ", address: "Main Street", phone: "", email: "", taxId: "123" })) data.set(key, value);
  return data;
}

describe("saveCompany", () => {
  beforeEach(() => {
    vi.clearAllMocks();
    workspace.mockResolvedValue({ organization: { id: "org-1" }, membership: { role: MembershipRole.OWNER, userId: "user-1" } });
    owner.mockResolvedValue({ id: "membership-1" });
    transaction.mockImplementation(async (callback) => callback({
      organizationMembership: { findFirst: owner }, organization: { update }, organizationProfile: { upsert }, auditLog: { create: audit },
    }));
  });

  it("saves owner-scoped details without replacing an existing logo", async () => {
    expect((await saveCompany(idle, form())).status).toBe("success");
    expect(update).toHaveBeenCalledWith({ where: { id: "org-1" }, data: { name: "Shop" } });
    expect(upsert).toHaveBeenCalledWith(expect.objectContaining({
      where: { organizationId: "org-1" },
      update: { address: "Main Street", phone: null, email: null, taxId: "123" },
    }));
    expect(audit).toHaveBeenCalledWith({ data: expect.objectContaining({ organizationId: "org-1", actorId: "user-1", action: "organization.profile_updated" }) });
  });

  it("stores an image signature and supports removing a logo", async () => {
    const data = form();
    data.set("logo", new File([new Uint8Array([137, 80, 78, 71, 13, 10, 26, 10])], "logo.png", { type: "image/png" }));
    expect((await saveCompany(idle, data)).status).toBe("success");
    expect(upsert).toHaveBeenLastCalledWith(expect.objectContaining({ update: expect.objectContaining({ logoType: "image/png", logo: expect.any(Uint8Array) }) }));
    const removal = form();
    removal.set("removeLogo", "on");
    expect((await saveCompany(idle, removal)).status).toBe("success");
    expect(upsert).toHaveBeenLastCalledWith(expect.objectContaining({ update: expect.objectContaining({ logo: null, logoType: null }) }));
  });

  it("rejects invalid images and oversized uploads before writing", async () => {
    const invalid = form();
    invalid.set("logo", new File(["not an image"], "logo.png", { type: "image/png" }));
    expect((await saveCompany(idle, invalid)).status).toBe("error");
    const oversized = form();
    oversized.set("logo", new File([new Uint8Array(256_001)], "large.png", { type: "image/png" }));
    expect((await saveCompany(idle, oversized)).status).toBe("error");
    expect(transaction).not.toHaveBeenCalled();
  });

  it("rejects non-owners and revoked owner access", async () => {
    workspace.mockResolvedValueOnce({ organization: { id: "org-1" }, membership: { role: MembershipRole.MANAGER, userId: "user-1" } });
    expect((await saveCompany(idle, form())).status).toBe("error");
    expect(transaction).not.toHaveBeenCalled();
    owner.mockResolvedValue(null);
    expect((await saveCompany(idle, form())).message).toContain("no longer available");
    expect(update).not.toHaveBeenCalled();
  });
});
