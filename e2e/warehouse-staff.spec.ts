import { randomUUID } from "node:crypto";
import { PrismaPg } from "@prisma/adapter-pg";
import { MembershipRole, PrismaClient } from "@prisma/client";
import { expect, test } from "@playwright/test";
import bcrypt from "bcryptjs";

const databaseUrl = process.env.WAREHOUSE_TEST_DATABASE_URL;
test.skip(!databaseUrl, "Requires the isolated local warehouse_check database.");

test("warehouse staff receive and transfer only assigned warehouse stock", async ({ page }, testInfo) => {
  if (!databaseUrl || new URL(databaseUrl).hostname !== "127.0.0.1" || new URL(databaseUrl).pathname !== "/warehouse_check") {
    throw new Error("Warehouse browser tests require the dedicated local warehouse_check database.");
  }
  const prisma = new PrismaClient({ adapter: new PrismaPg({ connectionString: databaseUrl }) });
  const unique = randomUUID();
  const email = `warehouse-staff-${unique}@example.test`;
  const ownerEmail = `warehouse-owner-${unique}@example.test`;
  const password = "e2e-secure-password-1";
  try {
    const passwordHash = await bcrypt.hash(password, 12);
    const user = await prisma.user.create({ data: { email, name: "Warehouse staff", emailVerified: new Date(), passwordHash } });
    const owner = await prisma.user.create({ data: { email: ownerEmail, name: "Owner", passwordHash } });
    const organization = await prisma.organization.create({ data: { name: `Warehouse test ${testInfo.project.name}`, slug: unique } });
    await prisma.organizationMembership.create({ data: { organizationId: organization.id, userId: owner.id, role: MembershipRole.OWNER } });
    const shop = await prisma.store.create({ data: { organizationId: organization.id, name: "Main Shop", code: "SHOP" } });
    const warehouse = await prisma.store.create({ data: { organizationId: organization.id, name: "Assigned Warehouse", code: "WAREHOUSE", type: "WAREHOUSE" } });
    const other = await prisma.store.create({ data: { organizationId: organization.id, name: "Other Warehouse", code: "OTHER", type: "WAREHOUSE" } });
    const product = await prisma.product.create({ data: { organizationId: organization.id, name: "Warehouse Soap" } });
    const variant = await prisma.productVariant.create({ data: { organizationId: organization.id, productId: product.id, sku: "SOAP", unitPrice: 10, singleUnitPrice: 10 } });
    await prisma.inventoryLevel.create({ data: { organizationId: organization.id, storeId: warehouse.id, variantId: variant.id, quantity: 3 } });
    const supplier = await prisma.supplier.create({ data: { organizationId: organization.id, businessName: "Delivery Supplier" } });
    const privateSupplier = await prisma.supplier.create({ data: { organizationId: organization.id, businessName: "Private Supplier" } });
    const item = { variantId: variant.id, productName: "Warehouse Soap", sku: "SOAP", orderedQuantity: 5, unitCost: 19, lineTotal: 95 };
    await prisma.purchaseOrder.create({
      data: { organizationId: organization.id, storeId: warehouse.id, supplierId: supplier.id, number: 1, subtotal: 95, items: { create: item } },
    });
    await prisma.purchaseOrder.create({
      data: { organizationId: organization.id, storeId: other.id, supplierId: privateSupplier.id, number: 2, subtotal: 95, items: { create: item } },
    });

    await page.goto("/login");
    await page.getByLabel("Email address").fill(ownerEmail);
    await page.getByLabel("Password").fill(password);
    await page.getByRole("button", { name: "Sign in" }).click();
    await expect(page).toHaveURL(/\/dashboard/);
    await page.goto("/team");
    const addEmployee = page.locator(".team-add-panel").nth(1);
    await addEmployee.getByLabel("Email address").fill(email);
    await addEmployee.getByLabel("Role").selectOption("WAREHOUSE_STAFF");
    await addEmployee.getByLabel(/Assigned Warehouse/).check();
    await addEmployee.getByRole("button", { name: "Grant organization access" }).click();
    await expect(addEmployee.getByRole("status")).toContainText("Employee access added");
    const membership = await prisma.organizationMembership.findUniqueOrThrow({
      where: { organizationId_userId: { organizationId: organization.id, userId: user.id } },
    });
    await prisma.organizationStoreAssignment.create({ data: { organizationId: organization.id, membershipId: membership.id, storeId: shop.id } });
    await page.getByRole("button", { name: "Sign out" }).click();
    await expect(page).toHaveURL(/\/login/);
    await page.goto("/login");
    await page.getByLabel("Email address").fill(email);
    await page.getByLabel("Password").fill(password);
    await page.getByRole("button", { name: "Sign in" }).click();
    await expect(page).toHaveURL(/\/inventory/);
    await expect(page.getByText("Assigned Warehouse").first()).toBeVisible();
    await expect(page.getByLabel("Active store")).toHaveCount(0);

    for (const path of ["/dashboard", "/products", "/products/export", "/inventory/export", "/purchasing", "/pos", "/reports", "/team"]) {
      await page.goto(path);
      await expect(page, `Warehouse access should be denied for ${path}`).toHaveURL(/\/inventory\?denied=1/);
    }

    await page.context().addCookies([{
      name: "saleserp-store-id", value: shop.id, url: new URL(page.url()).origin,
    }]);
    await page.goto("/inventory");
    await expect(page.getByText("Assigned Warehouse").first()).toBeVisible();
    await page.goto("/warehouse-receiving");
    await expect(page.getByRole("heading", { name: "Supplier receiving" })).toBeVisible();
    await expect(page.getByText("Private Supplier")).toHaveCount(0);
    await expect(page.getByText("Invoice", { exact: false })).toHaveCount(0);
    const order = page.locator(".purchase-order-card").first();
    await order.getByLabel("Receive Warehouse Soap").fill("2");
    await order.getByRole("button", { name: "Receive entered quantities" }).click();
    await expect(order).toContainText("2/5 received");
    await page.goto("/inventory");
    await expect(page.getByRole("row", { name: /Warehouse Soap/ }).first()).toContainText("5");
    const dispatch = page.locator(".inventory-transfer-form");
    await dispatch.getByLabel("Destination location").selectOption({ label: "Main Shop" });
    await dispatch.getByLabel("Product variant 1").selectOption(variant.id);
    await dispatch.getByLabel("Quantity").first().fill("2");
    await dispatch.getByLabel("Reason or reference").fill("Shop replenishment");
    await dispatch.getByRole("button", { name: "Dispatch stock" }).click();
    await expect(dispatch.getByRole("status")).toContainText("Stock dispatched");
    await expect(page.getByRole("button", { name: "Record loss" })).toHaveCount(0);
    expect(await prisma.inventoryLevel.findUniqueOrThrow({ where: { storeId_variantId: { storeId: warehouse.id, variantId: variant.id } } })).toMatchObject({ quantity: 3 });

    const stockRow = page.getByRole("row", { name: /Warehouse Soap/ }).first();
    const adjustment = stockRow.locator("details").filter({ hasText: "Request adjustment" });
    await adjustment.locator("summary").click();
    await adjustment.getByLabel("Quantity change (+ or -)").fill("1");
    await adjustment.getByLabel("Reason").fill("Additional unit found");
    await adjustment.getByRole("button", { name: "Request adjustment" }).click();
    await expect(adjustment.getByRole("status")).toContainText("Stock has not changed");
    const count = stockRow.locator("details").filter({ hasText: "Request count" });
    await count.locator("summary").click();
    await count.getByLabel("Physical count").fill("4");
    await count.getByLabel("Reason").fill("Shelf count");
    await count.getByRole("button", { name: "Request count" }).click();
    await expect(count.getByRole("status")).toContainText("Stock has not changed");
    const damage = stockRow.locator("details").filter({ hasText: "Request damage write-off" });
    await damage.locator("summary").click();
    await damage.getByLabel(/Damaged units/).fill("1");
    await damage.getByLabel("Reason").fill("Damaged box");
    await damage.getByRole("button", { name: "Request damage write-off" }).click();
    await expect(damage.getByRole("status")).toContainText("Stock has not changed");
    expect((await prisma.inventoryLevel.findUniqueOrThrow({ where: { storeId_variantId: { storeId: warehouse.id, variantId: variant.id } } })).quantity).toBe(3);

    await page.getByRole("button", { name: "Sign out" }).click();
    await expect(page).toHaveURL(/\/login/);
    await page.goto("/login");
    await page.getByLabel("Email address").fill(ownerEmail);
    await page.getByLabel("Password").fill(password);
    await page.getByRole("button", { name: "Sign in" }).click();
    await expect(page).toHaveURL(/\/dashboard/);
    await page.context().addCookies([{ name: "saleserp-store-id", value: warehouse.id, url: new URL(page.url()).origin }]);
    await page.goto("/inventory");
    const requests = page.locator("#stock-requests");
    for (const text of ["Count 4", "Damage 1", "Adjustment +1"]) {
      const request = requests.locator("article").filter({ hasText: text });
      await expect(request).toHaveCount(1);
      await request.getByRole("button", { name: "Approve" }).click();
      await expect(request).toHaveCount(0);
    }
    expect((await prisma.inventoryLevel.findUniqueOrThrow({ where: { storeId_variantId: { storeId: warehouse.id, variantId: variant.id } } })).quantity).toBe(4);
    await page.getByRole("button", { name: "Sign out" }).click();
    await expect(page).toHaveURL(/\/login/);
    await page.goto("/login");
    await page.getByLabel("Email address").fill(email);
    await page.getByLabel("Password").fill(password);
    await page.getByRole("button", { name: "Sign in" }).click();
    await expect(page).toHaveURL(/\/inventory/);
    await expect(page.locator("#stock-requests").locator("article").filter({ hasText: "approved" })).toHaveCount(3);
  } finally {
    await prisma.$disconnect();
  }
});
