import { defineConfig, devices } from "@playwright/test";
import { sampleHostCommand, sampleHostUrl } from "./shared/host.ts";

// Ordinary real-browser E2E against the single sample host. Screenshot capture lives in capture/ and has its
// own configuration (playwright.capture.config.ts), so it never runs as part of this suite.
export default defineConfig({
    testDir: "./src",
    fullyParallel: true,
    retries: process.env.CI ? 2 : 0,
    workers: process.env.CI ? 1 : undefined,
    reporter: [
        [
            "list",
        ],
        [
            "html",
            {
                open: "never",
            },
        ],
    ],
    use: {
        baseURL: sampleHostUrl,
        trace: "on-first-retry",
    },
    projects: [
        {
            name: "chromium",
            use: {
                ...devices["Desktop Chrome"],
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
