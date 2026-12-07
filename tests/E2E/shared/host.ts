// The single local sample host shared by the E2E suite (eng/e2e.ps1) and the screenshot capture
// (eng/screenshots.ps1). Playwright's webServer owns the process; an occupied port is a failure, never reused.
export const sampleHostPort = 5100;
export const sampleHostUrl = `http://127.0.0.1:${sampleHostPort}`;
export const sampleHostCommand =
  "dotnet run --project ../../samples/BlazorFlowGraph.Samples/BlazorFlowGraph.Samples.csproj" +
  ` --no-launch-profile --no-build --configuration Release -- --urls ${sampleHostUrl}`;
