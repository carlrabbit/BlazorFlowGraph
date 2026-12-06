import { expect, test } from "@playwright/test";

test("MinimalViewer renders the service graph as SVG in Chromium", async ({ page }) => {
  await page.goto("/");

  const graph = page.locator(".dataflow-graph");
  await expect(graph).toBeVisible();

  // A blank container must not pass: the known MinimalViewer node has to be drawn with its label.
  const node = graph.locator('svg g.dfv-node[data-node-id="service-a"]');
  await expect(node).toBeVisible({ timeout: 30_000 });
  await expect(node).toContainText("Service A");
});
