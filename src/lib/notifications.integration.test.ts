import { randomUUID } from "node:crypto";
import { PrismaPg } from "@prisma/adapter-pg";
import { PrismaClient } from "@prisma/client";
import { afterAll, beforeAll, describe, expect, it, vi } from "vitest";

const mocks = vi.hoisted(() => ({ client: null as PrismaClient | null, sendEmail: vi.fn() }));
vi.mock("@/lib/prisma", () => ({ get prisma() { return mocks.client; } }));
vi.mock("@/lib/email", () => ({ sendEmail: mocks.sendEmail }));

import { runScheduledNotifications } from "./notifications";

const url = process.env.WAREHOUSE_TEST_DATABASE_URL;

describe.skipIf(!url)("daily sales notifications on isolated PostgreSQL", () => {
  let prisma: PrismaClient;
  let organizationId: string;
  let ownerId: string;
  let managerId: string;

  beforeAll(async () => {
    if (!url || new URL(url).hostname !== "127.0.0.1" || new URL(url).pathname !== "/warehouse_check") throw new Error("Requires the dedicated local warehouse_check database.");
    prisma = new PrismaClient({ adapter: new PrismaPg({ connectionString: url }) });
    ownerId = (await prisma.user.create({ data: { email: `${randomUUID()}@example.test`, passwordHash: "test" } })).id;
    managerId = (await prisma.user.create({ data: { email: `${randomUUID()}@example.test`, passwordHash: "test" } })).id;
    const org = await prisma.organization.create({ data: { name: "Report test", slug: randomUUID(), timezone: "Africa/Accra" } });
    organizationId = org.id;
    const store = await prisma.store.create({ data: { organizationId, name: "Shop", code: "SHOP" } });
    await prisma.organizationMembership.create({ data: { organizationId, userId: ownerId, role: "OWNER" } });
    const manager = await prisma.organizationMembership.create({ data: { organizationId, userId: managerId, role: "MANAGER" } });
    await prisma.organizationStoreAssignment.create({ data: { organizationId, storeId: store.id, membershipId: manager.id } });
    const sale = async (number: number, total: number, paidAt: string | null) => prisma.order.create({ data: {
      organizationId, storeId: store.id, number, status: "PAID", subtotal: total, total,
      ...(paidAt ? { payments: { create: { method: "CASH", status: "SUCCEEDED", amount: total, createdAt: new Date(paidAt) } } } : {}),
    } });
    await sale(1, 100, "2026-11-20T20:59:00Z");
    await sale(2, 30, "2026-11-20T21:00:00Z");
    const old = await sale(3, 50, "2026-11-19T18:00:00Z");
    const free = await sale(4, 0, null);
    await prisma.refund.create({ data: { organizationId, storeId: store.id, orderId: old.id, amount: 20, reason: "Earlier sale", idempotencyKey: randomUUID(), createdAt: new Date("2026-11-20T19:00:00Z") } });
    await prisma.auditLog.create({ data: { organizationId, action: "pos.sale_completed", entityType: "Order", entityId: free.id, details: { total: "0" }, createdAt: new Date("2026-11-20T19:00:00Z") } });
    mocks.client = new Proxy(prisma, {
      get(target, property) {
        if (property === "organization") return { findMany: async () => [{ id: org.id, name: org.name, timezone: org.timezone, currency: org.currency, stores: [{ id: store.id, name: store.name }] }] };
        const value = Reflect.get(target, property, target);
        return typeof value === "function" ? value.bind(target) : value;
      },
    });
  });

  afterAll(async () => {
    if (!prisma) return;
    await prisma.inAppNotification.deleteMany({ where: { organizationId } });
    await prisma.auditLog.deleteMany({ where: { organizationId } });
    await prisma.refund.deleteMany({ where: { organizationId } });
    await prisma.payment.deleteMany({ where: { order: { organizationId } } });
    await prisma.order.deleteMany({ where: { organizationId } });
    await prisma.organization.delete({ where: { id: organizationId } });
    await prisma.user.deleteMany({ where: { id: { in: [ownerId, managerId] } } });
    await prisma.$disconnect();
  });

  it("reports payments, zero-value sales and refunds before 9 pm to owners and managers once", async () => {
    await runScheduledNotifications(new Date("2026-11-20T21:05:00Z"));
    const messages = await prisma.inAppNotification.findMany({ where: { organizationId, type: "DAILY_SALES_SUMMARY" } });
    expect(messages).toHaveLength(2);
    expect(messages[0].body).toContain("2 sales completed");
    expect(messages[0].body).toContain("80.00");
    expect(messages[0].body).toContain("20.00");
    expect(mocks.sendEmail).toHaveBeenCalledTimes(2);
    await runScheduledNotifications(new Date("2026-11-20T21:06:00Z"));
    expect(await prisma.inAppNotification.count({ where: { organizationId, type: "DAILY_SALES_SUMMARY" } })).toBe(2);
    expect(mocks.sendEmail).toHaveBeenCalledTimes(2);
  });
});
