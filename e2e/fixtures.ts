import { test as base, expect } from "@playwright/test";

export const test = base.extend({
  page: async ({ page }, use) => {
    page.on("dialog", async (dialog) => { await dialog.accept(); });
    await use(page);
  },
});

export { expect };
