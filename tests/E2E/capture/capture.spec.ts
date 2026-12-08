import { mkdirSync, readFileSync, statSync, writeFileSync } from "node:fs";
import { join } from "node:path";
import { expect, type Locator, type Page, test } from "@playwright/test";
import { type ImageRecord, type ScenarioId, type ScenarioRecord, scenarioIds } from "./scenarios.ts";

// Review-pack capture. Each scenario is one fresh page (fresh browser context per Playwright test).
// Each capture waits for the expected rendered content and for stable SVG markup over consecutive polls before
// the screenshot. Missing content or any page or console error fails the test; nothing is substituted.

const runDirectory = process.env.SCREENSHOT_RUN_DIR;
if (!runDirectory) {
    throw new Error("SCREENSHOT_RUN_DIR is not set; run capture through eng/screenshots.ps1.");
}
const imageDirectory = join(runDirectory, "images");
const resultDirectory = join(runDirectory, "results");
mkdirSync(imageDirectory, {
    recursive: true,
});
mkdirSync(resultDirectory, {
    recursive: true,
});

const selectedScenario = process.env.SCREENSHOT_SCENARIO;
const timeoutMs = 30_000;
const pollIntervalMs = 150;

type Meta = Omit<ImageRecord, "file" | "width" | "height" | "bytes">;

const liveNodes = (page: Page) => page.locator(".dataflow-graph svg g.dfv-node");
const liveEdges = (page: Page) => page.locator(".dataflow-graph svg g.dfv-edge");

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

// Returns the markup once two consecutive reads, pollIntervalMs apart, are equal (bounded by timeoutMs).
async function waitForStableMarkup(locator: Locator): Promise<string> {
    const deadline = Date.now() + timeoutMs;
    let previous: string | undefined;
    while (Date.now() < deadline) {
        const current = await locator.evaluate((element) => element.innerHTML);
        if (current.length > 0 && current === previous) {
            return current;
        }
        previous = current;
        await new Promise((resolve) => setTimeout(resolve, pollIntervalMs));
    }
    throw new Error(`Rendered markup did not stabilise within ${timeoutMs} ms.`);
}

// Captures a viewport (or full page) or an element, verifies the PNG is non-empty and records its real size.
async function shoot(
    target:
        | {
              kind: "page";
              page: Page;
              fullPage?: boolean;
          }
        | {
              kind: "element";
              locator: Locator;
          },
    file: string,
    meta: Meta,
    record: ScenarioRecord,
): Promise<void> {
    const path = join(imageDirectory, file);
    let width: number;
    let height: number;
    if (target.kind === "page") {
        const viewport = target.page.viewportSize() ?? {
            width: 0,
            height: 0,
        };
        await target.page.screenshot({
            path,
            animations: "disabled",
            caret: "hide",
            fullPage: target.fullPage ?? false,
        });
        width = viewport.width;
        height = target.fullPage ? Number(readFullHeight(path)) : viewport.height;
    } else {
        const box = await target.locator.boundingBox();
        if (!box) {
            throw new Error(`Element for ${file} has no bounding box.`);
        }
        await target.locator.screenshot({
            path,
            animations: "disabled",
            caret: "hide",
        });
        width = Math.round(box.width);
        height = Math.round(box.height);
    }
    const bytes = statSync(path).size;
    if (bytes === 0 || width === 0 || height === 0) {
        throw new Error(`Image ${file} is empty or has no size.`);
    }
    record.images.push({
        ...meta,
        file: `images/${file}`,
        width,
        height,
        bytes,
    });
}

// Full-page height is not exposed by Playwright's screenshot result; it is read from the PNG IHDR chunk.
function readFullHeight(path: string): number {
    const header = readFileSync(path).subarray(0, 24);
    return header.readUInt32BE(20);
}

async function openThemeWorkshop(page: Page): Promise<void> {
    await page.goto("/workshops/theme");
    await expect(page.getByTestId("theme-card")).toHaveCount(9, {
        timeout: timeoutMs,
    });
    await expect(page.locator("#vi-active-theme-label")).toContainText("Default Light Draft");
}

async function captureThemeCard(page: Page, scenario: number, file: string, state: string, record: ScenarioRecord) {
    const card = page.locator(`article[data-testid="theme-card"][data-scenario="${scenario}"]`);
    await expect(card).toBeVisible({
        timeout: timeoutMs,
    });
    await expect(card.locator(".vi-svg-frame svg")).toBeVisible();
    await waitForStableMarkup(card.locator(".vi-svg-frame"));
    const title = (await card.locator("h3").textContent()) ?? "";
    const nodeGroups = await card.locator("svg g.dfv-node").count();
    await shoot(
        {
            kind: "element",
            locator: card,
        },
        file,
        {
            route: "/workshops/theme",
            renderPath: "static",
            state: `${state}; static themed SVG preview (renderSnapshotToSvg), not a live graph`,
            expected: title,
            observed: `${nodeGroups} node groups in the static preview`,
        },
        record,
    );
}

const liveFixtures: Record<
    string,
    {
        route: string;
        nodes: string[];
        edges: number;
        groups?: string[];
    }
> = {
    linear: {
        route: "/scenarios/linear",
        nodes: [
            "Ingest",
            "Validate",
            "Store",
            "Notify",
        ],
        edges: 3,
    },
    branching: {
        route: "/scenarios/branching",
        nodes: [
            "Source",
            "Orders",
            "Inventory",
            "Settlement",
            "Export",
        ],
        edges: 5,
    },
    grouped: {
        route: "/scenarios/grouped",
        nodes: [
            "Front Door",
            "Planner",
            "Executor",
            "Warehouse",
            "Audit",
        ],
        edges: 4,
        groups: [
            "Application",
            "Storage",
        ],
    },
    "supporting-inputs": {
        route: "/scenarios/supporting-inputs",
        nodes: [
            "A",
            "B",
            "Normalize",
            "Transform",
            "Aggregate",
            "Export",
            "Schema",
            "Rules",
            "Reference",
            "Metrics",
        ],
        edges: 9,
    },
};

const themeCardScenarios: Partial<
    Record<
        ScenarioId,
        {
            card: number;
            state: string;
        }
    >
> = {
    "path-context": {
        card: 5,
        state: "default light draft; scenario 5 selected and focused dependency context",
    },
    diagnostics: {
        card: 7,
        state: "default light draft; scenario 7 warning and error annotations",
    },
    "search-context": {
        card: 4,
        state: "default light draft; scenario 4 matched and dimmed nodes",
    },
    "change-states": {
        card: 6,
        state: "default light draft; scenario 6 static change-state hints",
    },
};

async function runScenario(page: Page, id: ScenarioId, record: ScenarioRecord): Promise<void> {
    const liveMeta = (route: string, state: string, expected: string, observed: string): Meta => ({
        route,
        renderPath: "live",
        state,
        expected,
        observed,
    });

    if (id in themeCardScenarios) {
        const { card, state } = themeCardScenarios[id]!;
        await openThemeWorkshop(page);
        await captureThemeCard(page, card, `${id}.png`, state, record);
        return;
    }

    switch (id) {
        case "minimal": {
            await page.goto("/examples/minimal");
            await expect(page.locator('svg g.dfv-node[data-node-id="service-a"]')).toContainText("Service A", {
                timeout: timeoutMs,
            });
            await expect(liveNodes(page)).toHaveCount(6);
            await waitForStableMarkup(page.getByTestId("graph-region"));
            await shoot(
                {
                    kind: "page",
                    page,
                },
                "minimal.png",
                liveMeta(
                    "/examples/minimal",
                    "initial static snapshot, version 1",
                    "Six nodes including Service A.",
                    `${await liveNodes(page).count()} node groups drawn`,
                ),
                record,
            );
            return;
        }
        case "linear":
        case "branching":
        case "grouped":
        case "supporting-inputs": {
            const fixture = liveFixtures[id]!;
            await page.goto(fixture.route);
            await expect(page.getByTestId("scenario-id")).toBeVisible({
                timeout: timeoutMs,
            });
            for (const label of fixture.nodes) {
                await expect(page.locator(`.dataflow-graph svg g.dfv-node[aria-label="${label}"]`)).toBeVisible({
                    timeout: timeoutMs,
                });
            }
            await expect(liveEdges(page)).toHaveCount(fixture.edges);
            await waitForStableMarkup(page.getByTestId("graph-region"));
            await shoot(
                {
                    kind: "page",
                    page,
                },
                `${id}.png`,
                liveMeta(
                    fixture.route,
                    `live review fixture ${id}; Layered, LeftToRight`,
                    `Nodes: ${fixture.nodes.join(", ")}; ${fixture.edges} edges${fixture.groups ? `; groups: ${fixture.groups.join(", ")}` : ""}.`,
                    `${await liveNodes(page).count()} node groups, ${await liveEdges(page).count()} edge groups drawn; ${await page.locator(".dataflow-graph svg g.dfv-group").count()} group boundaries drawn${fixture.groups ? ` (expected ${fixture.groups.length}: ${fixture.groups.join(", ")})` : ""}`,
                ),
                record,
            );
            return;
        }
        case "incremental": {
            await page.goto("/examples/incremental");
            const status = page.getByTestId("incremental-status");
            await expect(page.locator('svg g.dfv-node[data-node-id="node-3"]')).toBeVisible({
                timeout: timeoutMs,
            });
            await expect(status).toHaveAttribute("data-node-count", "3");
            await waitForStableMarkup(page.getByTestId("graph-region"));
            await shoot(
                {
                    kind: "page",
                    page,
                },
                "incremental-before.png",
                liveMeta(
                    "/examples/incremental",
                    "initial graph, version 0, 3 nodes",
                    "API Gateway, Orders Service and Orders DB with two edges.",
                    `${await liveNodes(page).count()} node groups drawn`,
                ),
                record,
            );
            await page.getByTestId("add-node").click();
            await expect(page.locator('svg g.dfv-node[data-node-id="node-4"]')).toBeVisible({
                timeout: timeoutMs,
            });
            await expect(status).toHaveAttribute("data-version", "1");
            await waitForStableMarkup(page.getByTestId("graph-region"));
            await shoot(
                {
                    kind: "page",
                    page,
                },
                "incremental-after.png",
                liveMeta(
                    "/examples/incremental",
                    "same page after one Add Node click, version 1, 4 nodes",
                    "Three initial nodes retained plus node-4 (Node 4).",
                    `${await liveNodes(page).count()} node groups drawn`,
                ),
                record,
            );
            return;
        }
        case "semantic": {
            await page.goto("/examples/semantic");
            await expect(page.locator('svg g.dfv-node[aria-label="API Gateway"]')).toBeVisible({
                timeout: timeoutMs,
            });
            await expect(page.locator('svg g.dfv-node[aria-label="Event Bus"]')).toBeVisible();
            await waitForStableMarkup(page.getByTestId("graph-region"));
            await shoot(
                {
                    kind: "page",
                    page,
                },
                "semantic.png",
                liveMeta(
                    "/examples/semantic",
                    "initial annotated model; reporting worker and cache included",
                    "API Gateway, Orders Service, Inventory Service and Event Bus nodes.",
                    `${await liveNodes(page).count()} node groups drawn`,
                ),
                record,
            );
            return;
        }
        case "dense": {
            await page.goto("/workshops/stress");
            const status = page.getByTestId("stress-status");
            await expect(status).toHaveAttribute("data-node-count", "180", {
                timeout: timeoutMs,
            });
            await expect(status).toHaveAttribute("data-seed", "42");
            await expect(liveNodes(page).first()).toBeVisible({
                timeout: timeoutMs,
            });
            await waitForStableMarkup(page.getByTestId("graph-region"));
            const drawn = await liveNodes(page).count();
            expect(drawn, "dense graph must draw at least one node").toBeGreaterThan(0);
            await shoot(
                {
                    kind: "page",
                    page,
                },
                "dense.png",
                liveMeta(
                    "/workshops/stress",
                    "initial state: 180 nodes, density 0.020, seed 42",
                    "Non-empty SVG from the seeded generator; the drawn count depends on the renderer's viewport.",
                    `${drawn} of 180 node groups drawn`,
                ),
                record,
            );
            return;
        }
        case "layout": {
            await page.goto("/workshops/layout");
            await expect(page.locator('svg g.dfv-node[data-node-id="n8"]')).toBeVisible({
                timeout: timeoutMs,
            });
            await expect(page.getByTestId("layout-status")).toHaveAttribute("data-node-count", "8");
            await waitForStableMarkup(page.getByTestId("graph-region"));
            await shoot(
                {
                    kind: "page",
                    page,
                },
                "layout.png",
                liveMeta(
                    "/workshops/layout",
                    "initial 8 nodes, groups off, version 1",
                    "Node 1 to Node 8 with the regenerate control.",
                    `${await liveNodes(page).count()} node groups drawn`,
                ),
                record,
            );
            return;
        }
        case "themes": {
            await openThemeWorkshop(page);
            const themes = [
                [
                    "default-light-draft",
                    "Default Light Draft",
                    "themes-light.png",
                ],
                [
                    "default-dark-draft",
                    "Default Dark Draft",
                    "themes-dark.png",
                ],
                [
                    "high-contrast-draft",
                    "High Contrast Draft",
                    "themes-high-contrast.png",
                ],
            ] as const;
            let previous: string | undefined;
            for (const [value, name, file] of themes) {
                await page.locator("#vi-built-in-theme").selectOption(value);
                await expect(page.locator("#vi-active-theme-label")).toContainText(name);
                const markup = await waitForStableMarkup(
                    page.locator('article[data-testid="theme-card"][data-scenario="5"] .vi-svg-frame'),
                );
                if (previous !== undefined) {
                    expect(markup, `scenario 5 markup must change for ${name}`).not.toBe(previous);
                }
                previous = markup;
                await captureThemeCard(
                    page,
                    5,
                    file,
                    `scenario 5 path context under ${name}, selected through the built-in theme control`,
                    record,
                );
            }
            return;
        }
        default:
            throw new Error(`No capture is defined for scenario '${id}'.`);
    }
}

function writeRecord(id: string, record: ScenarioRecord): void {
    writeFileSync(join(resultDirectory, `${id}.json`), JSON.stringify(record, null, 2));
}

test.describe("review pack", () => {
    if (selectedScenario !== undefined && !(scenarioIds as readonly string[]).includes(selectedScenario)) {
        test(`unknown scenario '${selectedScenario}'`, () => {
            throw new Error(`Unknown scenario '${selectedScenario}'.`);
        });
    }

    if (selectedScenario === undefined) {
        test("gallery", async ({ page }) => {
            const record: ScenarioRecord = {
                scenario: "gallery",
                status: "complete",
                images: [],
                pageErrors: [],
            };
            const errors = collectErrors(page);
            try {
                await page.goto("/");
                await expect(page.locator("a.gallery-card")).toHaveCount(10);
                await shoot(
                    {
                        kind: "page",
                        page,
                        fullPage: true,
                    },
                    "gallery.png",
                    {
                        route: "/",
                        renderPath: "index",
                        state: "gallery index; examples, scenarios and workshops",
                        expected: "Ten gallery cards in Examples, Scenarios and Workshops.",
                        observed: "full-page capture of the static index",
                    },
                    record,
                );
                expect(errors, "no page or console errors").toEqual([]);
            } catch (error) {
                record.status = "failed";
                record.error = String(error);
                throw error;
            } finally {
                record.pageErrors.push(...errors);
                writeRecord("gallery", record);
            }
        });
    }

    for (const id of selectedScenario === undefined
        ? scenarioIds
        : [
              selectedScenario as ScenarioId,
          ]) {
        if (!(scenarioIds as readonly string[]).includes(id)) {
            continue;
        }
        test(id, async ({ page }) => {
            const record: ScenarioRecord = {
                scenario: id,
                status: "complete",
                images: [],
                pageErrors: [],
            };
            const errors = collectErrors(page);
            try {
                await runScenario(page, id, record);
                expect(errors, "no page or console errors").toEqual([]);
            } catch (error) {
                record.status = "failed";
                record.error = String(error);
                throw error;
            } finally {
                record.pageErrors.push(...errors);
                writeRecord(id, record);
            }
        });
    }
});
