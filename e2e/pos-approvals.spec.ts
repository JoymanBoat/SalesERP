import { randomUUID } from "node:crypto";
import { PrismaPg } from "@prisma/adapter-pg";
import { PrismaClient } from "@prisma/client";
import { expect, test } from "@playwright/test";
import bcrypt from "bcryptjs";

const databaseUrl = process.env.WAREHOUSE_TEST_DATABASE_URL;
test.skip(!databaseUrl, "Requires the isolated local warehouse_check database.");

test("cashier requests a refund and manager approves it", async ({ page }) => {
  if (!databaseUrl || new URL(databaseUrl).hostname !== "127.0.0.1" || new URL(databaseUrl).pathname !== "/warehouse_check") throw new Error("Requires the dedicated local warehouse_check database.");
  const prisma = new PrismaClient({ adapter: new PrismaPg({ connectionString: databaseUrl }) });
  const id = randomUUID();
  const password = "e2e-approval-password";
  const cashierEmail = `cashier-${id}@example.test`;
  const ownerEmail = `owner-${id}@example.test`;
  try {
    const hash = await bcrypt.hash(password, 12);
    const cashier = await prisma.user.create({ data: { email: cashierEmail, passwordHash: hash } });
    const owner = await prisma.user.create({ data: { email: ownerEmail, passwordHash: hash } });
    const organization = await prisma.organization.create({ data: { name: "POS approval browser test", slug: id } });
    const store = await prisma.store.create({ data: { organizationId: organization.id, name: "Shop", code: "SHOP" } });
    const register = await prisma.posRegister.create({ data: { organizationId: organization.id, storeId: store.id, name: "Till", code: "TILL" } });
    await prisma.organizationMembership.create({ data: { organizationId: organization.id, userId: owner.id, role: "OWNER" } });
    const membership = await prisma.organizationMembership.create({ data: { organizationId: organization.id, userId: cashier.id, role: "CASHIER" } });
    await prisma.organizationStoreAssignment.create({ data: { organizationId: organization.id, storeId: store.id, membershipId: membership.id } });
    await prisma.posRegisterAssignment.create({ data: { organizationId: organization.id, storeId: store.id, registerId: register.id, membershipId: membership.id } });
    const shift = await prisma.registerShift.create({ data: { organizationId: organization.id, storeId: store.id, registerId: register.id, openedById: owner.id, openingCash: 0 } });
    const order = await prisma.order.create({ data: {
      organizationId: organization.id, storeId: store.id, registerShiftId: shift.id, number: 1, status: "PAID", subtotal: 20, total: 20,
      items: { create: { productName: "Approval item", sku: "TEST", quantity: 2, unitPrice: 10, lineTotal: 20 } },
      payments: { create: { method: "CASH", status: "SUCCEEDED", amount: 20 } },
    } });
    async function signIn(email: string) {
      await page.goto("/login");
      await page.getByLabel("Email address").fill(email);
      await page.getByLabel("Password").fill(password);
      await page.getByRole("button", { name: "Sign in" }).click();
      await expect(page).not.toHaveURL(/\/login/);
    }
    await signIn(cashierEmail);
    await page.goto("/pos/transactions");
    const sale = page.locator(".transaction-card").filter({ hasText: "Approval item" });
    await sale.getByText("Request refund", { exact: true }).click();
    await sale.getByLabel(/Amount to refund/).fill("10");
    await sale.getByLabel("Reason", { exact: true }).fill("Customer request");
    await sale.getByRole("button", { name: "Request refund approval" }).click();
    await expect(sale.getByRole("status")).toContainText("Request submitted");
    expect(await prisma.refund.count({ where: { orderId: order.id } })).toBe(0);
    await page.getByRole("button", { name: "Sign out" }).click();
    await expect(page).toHaveURL(/\/login/);
    await signIn(ownerEmail);
    await page.goto("/pos/approvals");
    const pending = page.locator("article").filter({ hasText: "Sale #1" });
    await expect(pending).toContainText("REFUND");
    await pending.getByRole("button", { name: "Approve" }).click();
    await expect(pending).toHaveCount(0);
    expect(await prisma.refund.count({ where: { orderId: order.id } })).toBe(1);
    expect((await prisma.posApprovalRequest.findFirstOrThrow({ where: { orderId: order.id } })).status).toBe("APPROVED");
  } finally {
    await prisma.$disconnect();
  }
});
