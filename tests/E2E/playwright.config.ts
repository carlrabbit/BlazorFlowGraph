import { defineConfig, devices } from "@playwright/test";

// MinimalViewer on its registry port. Playwright owns the webServer process: a listener that already occupies
// the port is reported as a conflict instead of being reused or terminated.
const port = 5101;
const baseURL = `http://127.0.0.1:${port}`;

export default defineConfig({
  testDir: "./src",
  fullyParallel: true,
  retries: process.env.CI ? 2 : 0,
  workers: process.env.CI ? 1 : undefined,
  reporter: [["list"], ["html", { open: "never" }]],
  use: {
    baseURL,
    trace: "on-first-retry",
  },
  projects: [
    {
      name: "chromium",
      use: { ...devices["Desktop Chrome"] },
    },
  ],
  webServer: {
    command: `dotnet run --project ../../samples/MinimalViewer/MinimalViewer.csproj --no-launch-profile --no-build --configuration Release -- --urls ${baseURL}`,
    url: baseURL,
    reuseExistingServer: false,
    timeout: 120_000,
  },
});
