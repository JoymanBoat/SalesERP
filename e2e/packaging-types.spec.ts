import { expect, test } from "./fixtures";

test("packaging settings drive catalog dropdowns without changing existing product labels", async ({ page }) => {
  test.setTimeout(120_000);
  const email = `packaging-${Date.now()}@example.com`;
  await page.goto("/register");
  await page.getByLabel("Your name").fill("Packaging Owner");
  await page.getByLabel("Business name").fill(`Packaging Shop ${Date.now()}`);
  await page.getByLabel("First store name").fill("Main");
  await page.getByLabel("Business email").fill(email);
  await page.getByLabel("Password").fill("e2e-secure-password-1");
  await page.getByRole("button", { name: "Create business account" }).click();
  await expect(page).toHaveURL(/\/login\?registered=1/);
  await page.getByLabel("Email address").fill(email);
  await page.getByLabel("Password").fill("e2e-secure-password-1");
  await page.getByRole("button", { name: "Sign in" }).click();
  await expect(page).toHaveURL(/\/dashboard/, { timeout: 60_000 });

  await page.goto("/settings/packaging");
  await page.getByLabel("New base unit type").fill("vial");
  await page.getByLabel("New base unit type").locator("..").locator("..").getByRole("button", { name: "Add type" }).click();
  await page.getByLabel("New package type").fill("hamper");
  await page.getByLabel("New package type").locator("..").locator("..").getByRole("button", { name: "Add type" }).click();
  await expect(page.locator("article").filter({ hasText: "hamper" })).toBeVisible();

  await page.goto("/products");
  const create = page.locator(".form-panel form.record-form").first();
  await expect(create.locator('select[name="baseUnitName"] option[value="bottle"]')).toHaveCount(1);
  await expect(create.locator('select[name="packageUnitName"] option[value="crate"]')).toHaveCount(1);
  await create.getByLabel("Product name").fill("Test vials");
  await create.getByLabel("Selling price · GHS").fill("10");
  await create.locator('select[name="baseUnitName"]').selectOption("vial");
  await create.locator('select[name="packageUnitName"]').selectOption("hamper");
  await create.getByLabel("Units per package").fill("12");
  await create.getByLabel("Sell mode").selectOption("BOTH");
  await create.getByRole("button", { name: "Add product" }).click();
  await expect(page.getByText("Test vials was added to your catalog.")).toBeVisible();

  await page.goto("/settings/packaging");
  const hamper = page.locator("article").filter({ hasText: "hamper" });
  await hamper.getByRole("button", { name: "Disable" }).click();
  await expect(hamper.getByRole("button", { name: "Enable" })).toBeVisible();
  await page.goto("/products");
  await expect(create.locator('select[name="packageUnitName"] option[value="hamper"]')).toHaveCount(0);
  const product = page.getByRole("row", { name: /Test vials/ });
  await product.getByText("Edit product").click();
  const edit = product.locator(".product-edit-form");
  await expect(edit.locator('select[name="packageUnitName"]')).toHaveValue("hamper");
  await expect(edit.locator('select[name="baseUnitName"]')).toHaveValue("vial");
});
