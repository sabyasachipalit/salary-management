import { expect, test } from "@playwright/test";

test("hr manager can create, update, and delete an employee", async ({ page }) => {
  const suffix = Date.now();
  const fullName = `Smoke Employee ${suffix}`;
  const email = `smoke.employee.${suffix}@example.com`;

  await page.goto("/");

  await expect(page.getByRole("heading", { name: /employee roster/i })).toBeVisible();
  await page.getByRole("button", { name: /add employee/i }).click();

  await page.getByLabel("Full name").fill(fullName);
  await page.getByLabel("Email").fill(email);
  await page.getByLabel("Job title").fill("HR Analyst");
  await page.getByLabel("Department").fill("People Operations");
  await page.getByLabel("Annual salary").fill("88000");
  await page.getByLabel("Hired on").fill("2024-01-15");

  await page.getByRole("button", { name: /create employee/i }).click();

  await expect(page.getByText(/employee created/i)).toBeVisible();
  await page.getByLabel("Search").fill(fullName);

  const employeeRow = page.locator("tr", { hasText: fullName });
  await expect(employeeRow).toBeVisible();
  await expect(employeeRow).toContainText("HR Analyst");

  await page.getByLabel(`Edit ${fullName}`).click();
  await page.getByLabel("Department").fill("People Programs");
  await page.getByLabel("Annual salary").fill("91000");
  await page.getByRole("button", { name: /save changes/i }).click();

  await expect(page.getByText(/employee updated/i)).toBeVisible();
  await expect(employeeRow).toContainText("People Programs");
  await expect(employeeRow).toContainText("$91,000");

  page.once("dialog", (dialog) => dialog.accept());
  await page.getByLabel(`Delete ${fullName}`).click();

  await expect(page.getByText(/employee deleted/i)).toBeVisible();
  await expect(employeeRow).not.toBeVisible();
});