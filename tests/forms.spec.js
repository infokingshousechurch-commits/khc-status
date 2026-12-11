// Checks the guest sign-up path works. It fills the form but NEVER presses submit,
// so no fake guest is saved and no one is emailed or texted.
const { test, expect } = require('@playwright/test');

test('Plan Your Visit page sends guests to the seat form', async ({ page }) => {
  await page.goto('/plan-your-visit');
  await expect(page.locator('a[href="/seat"]').first()).toBeVisible();
});

test('Seat form can be filled in and is ready to send', async ({ page }) => {
  await page.goto('/seat');
  const form = page.locator('form.khcf');
  await expect(form).toBeVisible();
  await form.locator('input[name="first_name"]').fill('KHC Test');
  await form.locator('input[name="email"]').fill('test@example.com');
  await form.locator('input[name="phone"]').fill('2035550100');
  await expect(form.locator('input[name="planned_sunday"]')).not.toHaveValue('');
  await form.locator('input[name="needs_ride"]').first().check();
  const send = form.getByRole('button', { name: /plan my visit/i });
  await expect(send).toBeVisible();
  await expect(send).toBeEnabled();
  // Intentionally not clicked.
});
