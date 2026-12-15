import { randomUUID } from "node:crypto";
import { MembershipRole, PrismaClient } from "@prisma/client";
import { PrismaPg } from "@prisma/adapter-pg";
import { afterAll, beforeAll, beforeEach, describe, expect, it, vi } from "vitest";

const mocks = vi.hoisted(() => ({
  workspace: vi.fn(),
  client: null as PrismaClient | null,
}));

vi.mock("@/lib/prisma", () => ({ get prisma() { return mocks.client; } }));
vi.mock("@/lib/workspace", () => ({ getMutationWorkspace: mocks.workspace }));
vi.mock("next/cache", () => ({ revalidatePath: vi.fn() }));

import { updatePaymentModes } from "./actions";

const url = process.env.PAYMENT_MODES_TEST_DATABASE_URL;
const previous = { status: "idle" as const, message: "" };

describe.skipIf(!url)("Payment Modes Integration Tests", () => {
  let prisma: PrismaClient;
  let organizationId: string;
  let ownerId: string;
  let ownerMembershipId: string;

  beforeAll(async () => {
    if (!url || new URL(url).pathname !== "/payment_modes_check" || new URL(url).hostname !== "127.0.0.1") {
      throw new Error("Payment modes integration tests require the dedicated local payment_modes_check database.");
    }
    prisma = new PrismaClient({ adapter: new PrismaPg({ connectionString: url }) });
    mocks.client = prisma;

    const owner = await prisma.user.create({
      data: {
        email: `owner-${randomUUID()}@test.local`,
        passwordHash: "test",
      },
    });
    ownerId = owner.id;

    const organization = await prisma.organization.create({
      data: {
        name: `Payment Modes Test Org ${randomUUID()}`,
        slug: randomUUID(),
      },
    });
    organizationId = organization.id;

    const membership = await prisma.organizationMembership.create({
      data: {
        organizationId,
        userId: ownerId,
        role: MembershipRole.OWNER,
      },
    });
    ownerMembershipId = membership.id;
  });

  beforeEach(async () => {
    // Clean up payment mode settings before each test
    await prisma.paymentModeSetting.deleteMany({ where: { organizationId } });
  });

  afterAll(async () => {
    if (!prisma) return;
    if (organizationId) {
      await prisma.paymentModeSetting.deleteMany({ where: { organizationId } });
      await prisma.auditLog.deleteMany({ where: { organizationId } });
      await prisma.organization.delete({ where: { id: organizationId } });
    }
    if (ownerId) {
      await prisma.user.delete({ where: { id: ownerId } });
    }
    await prisma.$disconnect();
  });

  it("should enable payment modes for organization", async () => {
    const formData = new FormData();
    formData.set(
      "modes",
      JSON.stringify([
        { mode: "CASH", enabled: true, displayOrder: 0 },
        { mode: "MOMO", enabled: true, displayOrder: 1 },
      ])
    );

    mocks.workspace.mockResolvedValueOnce({
      organization: { id: organizationId },
      membership: { userId: ownerId, role: MembershipRole.OWNER },
    });

    const result = await updatePaymentModes(previous, formData);

    expect(result.status).toBe("success");
    expect(result.message).toBe("Payment modes updated successfully.");

    const modes = await prisma.paymentModeSetting.findMany({
      where: { organizationId },
    });

    expect(modes).toHaveLength(2);
    const cashMode = modes.find((m) => m.mode === "CASH");
    const momoMode = modes.find((m) => m.mode === "MOMO");

    expect(cashMode).toBeDefined();
    expect(cashMode?.enabled).toBe(true);
    expect(cashMode?.displayOrder).toBe(0);

    expect(momoMode).toBeDefined();
    expect(momoMode?.enabled).toBe(true);
    expect(momoMode?.displayOrder).toBe(1);
  });

  it("should disable payment modes", async () => {
    // First enable some modes
    await prisma.paymentModeSetting.createMany({
      data: [
        { organizationId, mode: "CASH", enabled: true, displayOrder: 0 },
        { organizationId, mode: "MOMO", enabled: true, displayOrder: 1 },
      ],
    });

    const formData = new FormData();
    formData.set(
      "modes",
      JSON.stringify([
        { mode: "CASH", enabled: false, displayOrder: 0 },
        { mode: "MOMO", enabled: true, displayOrder: 1 },
      ])
    );

    mocks.workspace.mockResolvedValueOnce({
      organization: { id: organizationId },
      membership: { userId: ownerId, role: MembershipRole.OWNER },
    });

    const result = await updatePaymentModes(previous, formData);

    expect(result.status).toBe("success");

    const cashMode = await prisma.paymentModeSetting.findUnique({
      where: {
        organizationId_mode: { organizationId, mode: "CASH" },
      },
    });

    expect(cashMode?.enabled).toBe(false);
  });

  it("should update display order of payment modes", async () => {
    const formData = new FormData();
    formData.set(
      "modes",
      JSON.stringify([
        { mode: "CASH", enabled: true, displayOrder: 2 },
        { mode: "MOMO", enabled: true, displayOrder: 0 },
        { mode: "CHEQUE", enabled: false, displayOrder: 1 },
        { mode: "BANK_TRANSFER", enabled: true, displayOrder: 3 },
      ])
    );

    mocks.workspace.mockResolvedValueOnce({
      organization: { id: organizationId },
      membership: { userId: ownerId, role: MembershipRole.OWNER },
    });

    const result = await updatePaymentModes(previous, formData);

    expect(result.status).toBe("success");

    const modes = await prisma.paymentModeSetting.findMany({
      where: { organizationId },
      orderBy: { displayOrder: "asc" },
    });

    expect(modes[0].mode).toBe("MOMO");
    expect(modes[0].displayOrder).toBe(0);

    expect(modes[1].mode).toBe("CHEQUE");
    expect(modes[1].displayOrder).toBe(1);

    expect(modes[2].mode).toBe("CASH");
    expect(modes[2].displayOrder).toBe(2);

    expect(modes[3].mode).toBe("BANK_TRANSFER");
    expect(modes[3].displayOrder).toBe(3);
  });

  it("should create audit log for payment mode changes", async () => {
    const formData = new FormData();
    formData.set(
      "modes",
      JSON.stringify([{ mode: "CASH", enabled: true, displayOrder: 0 }])
    );

    mocks.workspace.mockResolvedValueOnce({
      organization: { id: organizationId },
      membership: { userId: ownerId, role: MembershipRole.OWNER, id: ownerMembershipId },
    });

    await updatePaymentModes(previous, formData);

    const auditLogs = await prisma.auditLog.findMany({
      where: {
        organizationId,
        action: "settings.payment_modes_updated",
      },
    });

    expect(auditLogs.length).toBeGreaterThan(0);
    const log = auditLogs[0];
    expect(log.actorId).toBe(ownerId);
    expect(log.entityType).toBe("PaymentModeSetting");
  });

  it("should reject updates from non-owner", async () => {
    const user = await prisma.user.create({
      data: {
        email: `staff-${randomUUID()}@test.local`,
        passwordHash: "test",
      },
    });

    const membership = await prisma.organizationMembership.create({
      data: {
        organizationId,
        userId: user.id,
        role: MembershipRole.MANAGER,
      },
    });

    const formData = new FormData();
    formData.set(
      "modes",
      JSON.stringify([{ mode: "CASH", enabled: true, displayOrder: 0 }])
    );

    mocks.workspace.mockRejectedValueOnce(
      new Error("User does not have permission to change settings")
    );

    const result = await updatePaymentModes(previous, formData);

    expect(result.status).toBe("error");

    // Cleanup
    await prisma.organizationMembership.delete({ where: { id: membership.id } });
    await prisma.user.delete({ where: { id: user.id } });
  });

  it("should handle invalid payment mode data", async () => {
    const formData = new FormData();
    // Invalid displayOrder (negative)
    formData.set(
      "modes",
      JSON.stringify([
        { mode: "CASH", enabled: true, displayOrder: -1 },
      ])
    );

    mocks.workspace.mockResolvedValueOnce({
      organization: { id: organizationId },
      membership: { userId: ownerId, role: MembershipRole.OWNER },
    });

    const result = await updatePaymentModes(previous, formData);

    expect(result.status).toBe("error");
    expect(result.message).toContain("Invalid");
  });

  it("should handle malformed JSON in modes", async () => {
    const formData = new FormData();
    formData.set("modes", "not valid json");

    mocks.workspace.mockResolvedValueOnce({
      organization: { id: organizationId },
      membership: { userId: ownerId, role: MembershipRole.OWNER },
    });

    const result = await updatePaymentModes(previous, formData);

    expect(result.status).toBe("error");
  });

  it("should update existing payment mode settings", async () => {
    // Create initial setting
    await prisma.paymentModeSetting.create({
      data: {
        organizationId,
        mode: "CASH",
        enabled: false,
        displayOrder: 1,
      },
    });

    const formData = new FormData();
    formData.set(
      "modes",
      JSON.stringify([
        { mode: "CASH", enabled: true, displayOrder: 0 },
      ])
    );

    mocks.workspace.mockResolvedValueOnce({
      organization: { id: organizationId },
      membership: { userId: ownerId, role: MembershipRole.OWNER },
    });

    const result = await updatePaymentModes(previous, formData);

    expect(result.status).toBe("success");

    const mode = await prisma.paymentModeSetting.findUnique({
      where: {
        organizationId_mode: { organizationId, mode: "CASH" },
      },
    });

    expect(mode?.enabled).toBe(true);
    expect(mode?.displayOrder).toBe(0);
  });

  it("should handle all four payment mode types", async () => {
    const formData = new FormData();
    formData.set(
      "modes",
      JSON.stringify([
        { mode: "CASH", enabled: true, displayOrder: 0 },
        { mode: "MOMO", enabled: true, displayOrder: 1 },
        { mode: "CHEQUE", enabled: true, displayOrder: 2 },
        { mode: "BANK_TRANSFER", enabled: true, displayOrder: 3 },
      ])
    );

    mocks.workspace.mockResolvedValueOnce({
      organization: { id: organizationId },
      membership: { userId: ownerId, role: MembershipRole.OWNER },
    });

    const result = await updatePaymentModes(previous, formData);

    expect(result.status).toBe("success");

    const modes = await prisma.paymentModeSetting.findMany({
      where: { organizationId },
    });

    expect(modes).toHaveLength(4);
    expect(modes.map((m) => m.mode)).toEqual(
      expect.arrayContaining(["CASH", "MOMO", "CHEQUE", "BANK_TRANSFER"])
    );
  });

  it("should support OTHER payment mode with custom name", async () => {
    const formData = new FormData();
    formData.set(
      "modes",
      JSON.stringify([
        { mode: "CASH", enabled: true, displayOrder: 0 },
        { mode: "OTHER", enabled: true, displayOrder: 1, customName: "Crypto Payment" },
      ])
    );

    mocks.workspace.mockResolvedValueOnce({
      organization: { id: organizationId },
      membership: { userId: ownerId, role: MembershipRole.OWNER },
    });

    const result = await updatePaymentModes(previous, formData);

    expect(result.status).toBe("success");

    const otherMode = await prisma.paymentModeSetting.findUnique({
      where: {
        organizationId_mode: { organizationId, mode: "OTHER" },
      },
    });

    expect(otherMode?.enabled).toBe(true);
    expect(otherMode?.customName).toBe("Crypto Payment");
    expect(otherMode?.displayOrder).toBe(1);
  });
});
