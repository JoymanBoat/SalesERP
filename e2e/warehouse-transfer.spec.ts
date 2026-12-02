import { expect, test } from "@playwright/test";

test("owner dispatches multiple products to a warehouse and confirms a partial receipt", async ({ page }, testInfo) => {
  const unique = `${Date.now()}-${testInfo.project.name}`;
  const email = `warehouse-${unique}@example.com`;
  const password = "e2e-secure-password-1";
  await page.goto("/register");
  await page.getByLabel("Your name").fill("Warehouse Owner");
  await page.getByLabel("Business name").fill(`Warehouse ${unique}`);
  await page.getByLabel("First store name").fill("Main Shop");
  await page.getByLabel("Business email").fill(email);
  await page.getByLabel("Password").fill(password);
  await page.getByRole("button", { name: "Create business account" }).click();
  await page.getByLabel("Email address").fill(email);
  await page.getByLabel("Password").fill(password);
  await page.getByRole("button", { name: "Sign in" }).click();
  await expect(page).toHaveURL(/\/dashboard/);

  await page.goto("/stores");
  const createLocation = page.locator(".store-create-form");
  await createLocation.getByLabel("Location type").selectOption("WAREHOUSE");
  await createLocation.getByLabel("Store name").fill("Central Warehouse");
  await createLocation.getByLabel("Store code").fill("WAREHOUSE");
  await createLocation.getByRole("button", { name: "Create location" }).click();
  await expect(createLocation.getByRole("status")).toContainText("Location created");

  for (const [name, sku] of [["Transfer Soap", `SOAP-${unique}`], ["Transfer Rice", `RICE-${unique}`]]) {
    await page.goto("/products");
    const productForm = page.locator("form.record-form").filter({ has: page.getByRole("button", { name: "Add product" }) });
    await productForm.getByLabel("Product name").fill(name);
    await productForm.getByLabel("SKU", { exact: true }).fill(sku.toUpperCase());
    await productForm.getByLabel("Selling price · GHS").fill("10");
    await productForm.getByLabel("Opening stock").fill("10");
    await productForm.getByRole("button", { name: "Add product" }).click();
    await expect(productForm.locator(".form-success")).toBeVisible();
  }

  await page.goto("/inventory");
  expect(await page.evaluate(() => document.documentElement.scrollWidth <= document.documentElement.clientWidth)).toBe(true);
  if (testInfo.project.name === "mobile") {
    const table = page.locator(".inventory-table-panel .table-scroll");
    const dimensions = await table.evaluate((element) => {
      element.scrollLeft = element.scrollWidth;
      return { width: element.clientWidth, contentWidth: element.scrollWidth, scrollLeft: element.scrollLeft };
    });
    expect(dimensions.contentWidth).toBeGreaterThan(dimensions.width);
    expect(dimensions.scrollLeft).toBeGreaterThan(0);
  }
  const dispatch = page.locator(".inventory-transfer-form");
  await dispatch.getByLabel("Destination location").selectOption({ label: "Central Warehouse" });
  const firstVariant = await dispatch.getByLabel("Product variant 1").locator("option").filter({ hasText: "Transfer Soap" }).getAttribute("value");
  if (!firstVariant) throw new Error("Soap variant was not available.");
  await dispatch.getByLabel("Product variant 1").selectOption(firstVariant);
  await dispatch.getByLabel("Quantity").first().fill("4");
  await dispatch.getByRole("button", { name: "Add product" }).click();
  const secondVariant = await dispatch.getByLabel("Product variant 2").locator("option").filter({ hasText: "Transfer Rice" }).getAttribute("value");
  if (!secondVariant) throw new Error("Rice variant was not available.");
  await dispatch.getByLabel("Product variant 2").selectOption(secondVariant);
  await dispatch.getByLabel("Quantity").nth(1).fill("3");
  await dispatch.getByLabel("Reason or reference").fill("Warehouse restock");
  await dispatch.getByRole("button", { name: "Dispatch stock" }).click();
  await expect(dispatch.getByRole("status")).toContainText("Stock dispatched");
  await expect(page.locator(".transfer-history-item").first()).toContainText("4 sent · 0 received · 0 lost · 4 in transit");

  await page.getByLabel("Active store").selectOption({ label: "Central Warehouse · WAREHOUSE" });
  await expect(page).toHaveURL(/\/dashboard/);
  await page.goto("/inventory");
  const shipment = page.locator(".transfer-history-item").first();
  const soap = shipment.locator("div").filter({ hasText: "Transfer Soap" }).first();
  await expect(soap).toContainText("4 sent · 0 received · 0 lost · 4 in transit");
  const receipt = soap.locator("form").first();
  await receipt.getByLabel("Quantity").fill("2");
  await receipt.getByRole("button", { name: "Receive", exact: true }).click();
  await expect(soap).toContainText("4 sent · 2 received · 0 lost · 2 in transit");
  const loss = soap.locator("form").last();
  await loss.getByLabel("Quantity").fill("1");
  await loss.getByLabel("Loss reason").fill("Damaged in transit");
  await loss.getByRole("button", { name: "Record loss" }).click();
  await expect(soap).toContainText("4 sent · 2 received · 1 lost · 1 in transit");
  await expect(page.getByRole("row", { name: /Transfer Soap/ }).first()).toContainText("2");
  expect(await page.evaluate(() => document.documentElement.scrollWidth <= document.documentElement.clientWidth)).toBe(true);
});
