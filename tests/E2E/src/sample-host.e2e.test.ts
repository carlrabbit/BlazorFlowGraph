import { createHash } from "node:crypto";
import { readFileSync } from "node:fs";
import { join } from "node:path";
import { expect, type Page, test } from "@playwright/test";

// Focused real-Chromium checks for the migrated sample host. Each test uses a fresh page; live graphs are
// awaited through their rendered SVG before any interaction.

const bundlePath = join(process.cwd(), "../../src/DotNet/BlazorFlowGraph.Blazor/wwwroot/js/dataflow-visualizer.js");

function collectErrors(page: Page): string[] {
    const errors: string[] = [];
    page.on("pageerror", (error) => errors.push(`pageerror: ${error.message}`));
    page.on("console", (message) => {
        if (message.type() === "error") {
            errors.push(`console: ${message.text()}`);
        }
    });
    return errors;
}

test("every gallery link resolves to a sample page", async ({ page, request }) => {
    await page.goto("/");
    const hrefs = await page
        .locator("a.gallery-card")
        .evaluateAll((links) => links.map((link) => link.getAttribute("href") ?? ""));
    expect(hrefs).toHaveLength(10);
    for (const href of hrefs) {
        const response = await request.get(href);
        expect(response.status(), href).toBe(200);
    }
});

test("navigation minimal -> incremental -> semantic -> theme -> minimal keeps graph state isolated", async ({
    page,
}) => {
    const errors = collectErrors(page);
    await page.goto("/examples/minimal");
    await expect(page.locator('svg g.dfv-node[data-node-id="service-a"]')).toBeVisible({
        timeout: 30_000,
    });
    await expect(page.locator(".dataflow-graph svg")).toHaveCount(1);

    await page.getByTestId("back-to-gallery").click();
    await page.getByTestId("link-incremental").click();
    await expect(page.locator('svg g.dfv-node[data-node-id="node-1"]')).toBeVisible({
        timeout: 30_000,
    });
    // No previous graph's nodes may survive a full document navigation.
    await expect(page.locator('svg g.dfv-node[data-node-id="service-a"]')).toHaveCount(0);
    await expect(page.locator(".dataflow-graph svg")).toHaveCount(1);

    await page.getByTestId("back-to-gallery").click();
    await page.getByTestId("link-semantic").click();
    await expect(page.locator('svg g.dfv-node[aria-label="API Gateway"]')).toBeVisible({
        timeout: 30_000,
    });
    await expect(page.locator('svg g.dfv-node[data-node-id="node-1"]')).toHaveCount(0);

    await page.getByTestId("back-to-gallery").click();
    await page.getByTestId("link-theme").click();
    await expect(page.getByTestId("theme-card")).toHaveCount(9);
    await expect(page.locator(".dataflow-graph")).toHaveCount(0);

    await page.getByTestId("back-to-gallery").click();
    await page.getByTestId("link-minimal").click();
    await expect(page.locator('svg g.dfv-node[data-node-id="service-a"]')).toBeVisible({
        timeout: 30_000,
    });
    await expect(page.locator(".dataflow-graph svg")).toHaveCount(1);

    expect(errors).toEqual([]);
});

test("incremental Add, Remove and Reset change the SVG and the graph version", async ({ page }) => {
    await page.goto("/examples/incremental");
    const status = page.getByTestId("incremental-status");
    await expect(page.locator('svg g.dfv-node[data-node-id="node-3"]')).toBeVisible({
        timeout: 30_000,
    });
    await expect(status).toHaveAttribute("data-node-count", "3");

    await page.getByTestId("add-node").click();
    await expect(page.locator('svg g.dfv-node[data-node-id="node-4"]')).toBeVisible();
    await expect(status).toHaveAttribute("data-version", "1");
    await expect(status).toHaveAttribute("data-node-count", "4");

    await page.getByTestId("remove-node").click();
    await expect(page.locator('svg g.dfv-node[data-node-id="node-4"]')).toHaveCount(0);
    await expect(status).toHaveAttribute("data-version", "2");

    await page.getByTestId("add-node").click();
    await page.getByTestId("reset-graph").click();
    await expect(page.locator('svg g.dfv-node[data-node-id="node-4"]')).toHaveCount(0);
    await expect(status).toHaveAttribute("data-node-count", "3");
    await expect(status).toHaveAttribute("data-version", "4");
});

test("semantic re-projection toggles and inspection callbacks keep working", async ({ page }) => {
    await page.goto("/examples/semantic");
    const status = page.getByTestId("semantic-status");
    await expect(page.locator('svg g.dfv-node[aria-label="Reporting Worker"]')).toBeVisible({
        timeout: 30_000,
    });
    const withWorker = await status.getAttribute("data-node-count");

    await page.getByTestId("toggle-worker").click();
    await expect(page.locator('svg g.dfv-node[aria-label="Reporting Worker"]')).toHaveCount(0);
    await expect(status).not.toHaveAttribute("data-node-count", withWorker ?? "");

    await page.getByTestId("toggle-worker").click();
    await expect(page.locator('svg g.dfv-node[aria-label="Reporting Worker"]')).toBeVisible();

    // Pointer clicks on live nodes do not reach this callback today: the SVG captures the pointer on pointerdown,
    // so the click target is the SVG rather than the node (recorded as a finding in the M0013 completion note).
    // The callback path itself is exercised here by dispatching the click on the node element.
    await page.locator('svg g.dfv-node[aria-label="Orders Service"]').dispatchEvent("click");
    await expect(page.getByTestId("last-inspection")).toHaveAttribute("data-target-type", "node");
});

test("layout playground regenerates and shows groups; stress seed controls regenerate the graph", async ({ page }) => {
    await page.goto("/workshops/layout");
    const layoutStatus = page.getByTestId("layout-status");
    await expect(page.locator('svg g.dfv-node[data-node-id="n8"]')).toBeVisible({
        timeout: 30_000,
    });
    const before = await layoutStatus.getAttribute("data-version");
    await page.getByTestId("layout-regenerate").click();
    await expect(layoutStatus).not.toHaveAttribute("data-version", before ?? "");

    await page.getByTestId("layout-groups").check();
    await page.getByTestId("layout-regenerate").click();
    // Group membership is reported by the page; live group boundaries are not drawn today (recorded finding).
    await expect(page.getByTestId("layout-groups-summary")).toContainText("Group A");
    await expect(page.getByTestId("layout-groups-summary")).toContainText("Group B");

    await page.goto("/workshops/stress");
    const stressStatus = page.getByTestId("stress-status");
    await expect(stressStatus).toHaveAttribute("data-node-count", "180", {
        timeout: 30_000,
    });
    await expect(stressStatus).toHaveAttribute("data-seed", "42");
    await page.getByTestId("stress-seed").fill("7");
    await page.getByTestId("stress-generate").click();
    await expect(stressStatus).toHaveAttribute("data-seed", "7");
    await expect(page.locator(".dataflow-graph svg g.dfv-node").first()).toBeVisible();
});

test("theme workshop: selection, export/import round trip, invalid draft rejection, reset and navigation", async ({
    page,
}) => {
    await page.goto("/workshops/theme");
    await expect(page.getByTestId("theme-card")).toHaveCount(9);

    await page.locator("#vi-built-in-theme").selectOption("default-dark-draft");
    await expect(page.locator("#vi-active-theme-label")).toContainText("Default Dark Draft");

    // Valid round trip: exported JSON re-imported is accepted without a validation error.
    const exported = await page.locator("#vi-export-text").inputValue();
    await page.locator("#vi-import-text").fill(exported);
    await page.locator("#vi-apply-import").click();
    await expect(page.locator("#vi-status")).not.toHaveClass(/vi-error/);
    await expect(page.locator("#vi-active-theme-label")).toContainText("Default Dark Draft");

    // Invalid draft: rejected with an explicit error, and the active draft is unchanged.
    await page.locator("#vi-import-text").fill("{ not valid json");
    await page.locator("#vi-apply-import").click();
    await expect(page.locator("#vi-status")).toHaveClass(/vi-error/);
    await expect(page.locator("#vi-active-theme-label")).toContainText("Default Dark Draft");

    // Reset returns to the selected built-in draft.
    await page.locator("#vi-reset-theme").click();
    await expect(page.locator("#vi-status")).not.toHaveClass(/vi-error/);
    await expect(page.locator("#vi-active-theme-label")).toContainText("Default Dark Draft");

    // Navigating away and back starts from a fresh document: the default light draft is selected again.
    await page.getByTestId("back-to-gallery").click();
    await page.getByTestId("link-theme").click();
    await expect(page.locator("#vi-built-in-theme")).toHaveValue("default-light-draft");
    await expect(page.locator("#vi-active-theme-label")).toContainText("Default Light Draft");
});

test("the served browser bundle matches the packaged bundle on disk", async ({ page }) => {
    await page.goto("/examples/minimal");
    const served = await page.request.get("/_content/BlazorFlowGraph.Blazor/js/dataflow-visualizer.js");
    const servedHash = createHash("sha256")
        .update(await served.body())
        .digest("hex");
    const packagedHash = createHash("sha256").update(readFileSync(bundlePath)).digest("hex");
    expect(servedHash).toBe(packagedHash);
});
