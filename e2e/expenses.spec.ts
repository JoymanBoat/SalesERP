import { randomUUID } from "node:crypto";
import { PrismaPg } from "@prisma/adapter-pg";
import { PrismaClient } from "@prisma/client";
import { expect, test } from "@playwright/test";
import bcrypt from "bcryptjs";

const databaseUrl = process.env.WAREHOUSE_TEST_DATABASE_URL;
test.skip(!databaseUrl, "Requires the isolated local warehouse_check database.");

test("records, edits, downloads and voids an expense", async ({ page }) => {
  if (!databaseUrl || new URL(databaseUrl).hostname !== "127.0.0.1" || new URL(databaseUrl).pathname !== "/warehouse_check") throw new Error("Requires the dedicated local warehouse_check database.");
  const prisma = new PrismaClient({ adapter: new PrismaPg({ connectionString: databaseUrl }) });
  const unique = randomUUID();
  const email = `expense-${unique}@example.test`;
  const password = "e2e-expense-password";
  try {
    const user = await prisma.user.create({ data: { email, passwordHash: await bcrypt.hash(password, 12) } });
    const organization = await prisma.organization.create({ data: { name: "Expense browser test", slug: unique } });
    await prisma.organizationMembership.create({ data: { organizationId: organization.id, userId: user.id, role: "OWNER" } });
    await prisma.store.create({ data: { organizationId: organization.id, name: "Test shop", code: "TEST" } });
    await page.goto("/login");
    await page.getByLabel("Email address").fill(email);
    await page.getByLabel("Password").fill(password);
    await page.getByRole("button", { name: "Sign in" }).click();
    await expect(page).toHaveURL(/\/dashboard/);
    await page.goto("/settings/expense-categories");
    await page.getByLabel("Category name").fill("Transport");
    await page.getByRole("button", { name: "Add category" }).click();
    await expect(page.getByRole("status")).toContainText("Category added");
    await page.goto("/expenses");
    const form = page.locator("form").filter({ has: page.getByRole("button", { name: "Record expense" }) });
    await form.getByLabel("Description").fill("Delivery fuel");
    await form.getByLabel("Category").selectOption("Transport");
    await form.getByLabel("Amount").fill("25.50");
    await form.getByLabel("Receipt").setInputFiles({ name: "receipt.pdf", mimeType: "application/pdf", buffer: Buffer.from("%PDF-1.4 test") });
    await form.getByRole("button", { name: "Record expense" }).click();
    await expect(form.getByRole("status")).toContainText("Expense recorded");
    const item = page.locator(".movement-item").filter({ hasText: "Delivery fuel" });
    await expect(item).toContainText("25.50");
    const downloadPromise = page.waitForEvent("download");
    await item.getByRole("link", { name: "Download receipt" }).click();
    expect((await downloadPromise).suggestedFilename()).toBe("expense-receipt.pdf");
    await item.getByText("Edit expense").click();
    await item.getByLabel("Amount").fill("30.00");
    await item.getByRole("button", { name: "Save changes" }).click();
    await expect(item).toContainText("30.00");
    await item.locator("summary").filter({ hasText: "Void expense" }).click();
    await item.getByLabel("Reason for voiding").fill("Duplicate expense");
    await item.getByRole("button", { name: "Void expense" }).click();
    await expect(item).toContainText("VOIDED");
    await expect(page.getByRole("heading", { name: "Expense report" }).locator("..").locator("..")).toContainText("0.00");
  } finally {
    await prisma.$disconnect();
  }
});
