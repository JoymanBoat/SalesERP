import { expect, test } from "@playwright/test";

test("confirms business changes while search and held-cart saves remain unprompted", async ({ page }) => {
  test.setTimeout(120_000);
  const unique = `${Date.now()}`;
  await page.goto("/register");
  await page.getByLabel("Your name").fill("Confirmation Owner");
  await page.getByLabel("Business name").fill(`Confirmation Shop ${unique}`);
  await page.getByLabel("First store name").fill("Main");
  await page.getByLabel("Business email").fill(`confirmation-${unique}@example.com`);
  await page.getByLabel("Password").fill("e2e-secure-password-1");
  await page.getByRole("button", { name: "Create business account" }).click();
  await expect(page).toHaveURL(/\/login\?registered=1/);
  await page.getByLabel("Email address").fill(`confirmation-${unique}@example.com`);
  await page.getByLabel("Password").fill("e2e-secure-password-1");
  await page.getByRole("button", { name: "Sign in" }).click();
  await expect(page).toHaveURL(/\/dashboard/, { timeout: 60_000 });

  await page.goto("/products");
  await page.getByLabel("Product name").fill("Confirmation Soap");
  await page.getByLabel("Selling price · GHS").fill("12.50");
  await page.getByLabel("Opening stock").fill("10");
  page.once("dialog", async (dialog) => {
    expect(dialog.message()).toContain("Add product");
    await dialog.dismiss();
  });
  await page.getByRole("button", { name: "Add product" }).click();
  await expect(page.getByText("Confirmation Soap was added to your catalog.")).toHaveCount(0);
  await expect(page.getByLabel("Product name")).toHaveValue("Confirmation Soap");
  const checkPage = await page.context().newPage();
  await checkPage.goto("/products?q=Confirmation%20Soap");
  await expect(checkPage.getByText("No products match “Confirmation Soap”.")).toBeVisible();
  await checkPage.close();
  page.once("dialog", async (dialog) => { await dialog.accept(); });
  await page.getByRole("button", { name: "Add product" }).click();
  await expect(page.getByText("Confirmation Soap was added to your catalog.")).toBeVisible();

  await page.goto("/register-shifts");
  page.once("dialog", async (dialog) => { await dialog.accept(); });
  await page.getByRole("button", { name: "Open register shift" }).click();
  await expect(page.getByRole("button", { name: "Close register shift" })).toBeVisible();

  await page.goto("/pos");
  await page.getByLabel(/Search products by name/).fill("Confirmation Soap");
  await page.getByRole("button", { name: /Confirmation Soap/ }).click();
  let dialogs = 0;
  const countDialog = async (dialog: import("@playwright/test").Dialog) => {
    dialogs += 1;
    await dialog.dismiss();
  };
  page.on("dialog", countDialog);
  await page.getByRole("button", { name: "Save as held cart" }).click();
  await expect(page.getByRole("button", { name: "Complete sale" })).toBeVisible();
  expect(dialogs).toBe(0);
  page.off("dialog", countDialog);
  page.once("dialog", async (dialog) => {
    expect(dialog.message()).toContain("Complete this sale");
    await dialog.dismiss();
  });
  await page.getByRole("button", { name: "Complete sale" }).click();
  await expect(page.getByRole("button", { name: "Complete sale" })).toBeVisible();
  page.once("dialog", async (dialog) => { await dialog.accept(); });
  await page.getByRole("button", { name: "Complete sale" }).click();
  await expect(page.getByText(/Sale completed/)).toBeVisible();

  await page.goto("/inventory");
  page.on("dialog", countDialog);
  await page.getByRole("searchbox", { name: /search/i }).first().fill("Confirmation Soap");
  await page.getByRole("searchbox", { name: /search/i }).first().press("Enter");
  expect(dialogs).toBe(0);
  page.off("dialog", countDialog);
  await expect(page.getByRole("row", { name: /Confirmation Soap/ }).first()).toContainText("9");
});
