import { defineConfig, devices } from "@playwright/test";
import { sampleHostCommand, sampleHostUrl } from "./shared/host.ts";

// Screenshot capture for the review pack. Fixed viewport, one worker, reduced motion, light colour scheme.
// The run directory (SCREENSHOT_RUN_DIR) is supplied by eng/screenshots.ps1 and is the only output location.
const viewport = {
    width: 1440,
    height: 1000,
};

export default defineConfig({
    testDir: "./capture",
    fullyParallel: false,
    workers: 1,
    retries: 0,
    reporter: [
        [
            "list",
        ],
    ],
    outputDir: process.env.SCREENSHOT_RUN_DIR
        ? `${process.env.SCREENSHOT_RUN_DIR}/diagnostics`
        : "test-results-capture",
    use: {
        baseURL: sampleHostUrl,
        trace: "off",
        video: "off",
        screenshot: "off",
    },
    projects: [
        {
            name: "capture-chromium",
            use: {
                ...devices["Desktop Chrome"],
                viewport,
                deviceScaleFactor: 1,
                colorScheme: "light",
                reducedMotion: "reduce",
            },
        },
    ],
    webServer: {
        command: sampleHostCommand,
        url: sampleHostUrl,
        reuseExistingServer: false,
        timeout: 120_000,
    },
});
