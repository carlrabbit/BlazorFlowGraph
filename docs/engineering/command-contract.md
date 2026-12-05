# Engineering command contract (forwarder)

The canonical engineering commands are the Windows PowerShell 7 scripts under `eng/`. The normative contract, including
behavior, failure semantics and publication boundaries, is the [Windows command contract](windows-command-contract.md).
The Bash commands and their hosted-CI routing were retired in M0012.

| Command | Purpose |
|---|---|
| `eng/restore.ps1` | `dotnet restore BlazorFlowGraph.slnx` and `bun install --frozen-lockfile` |
| `eng/build.ps1 [-Version <v>] [-Tag <t>]` | TypeScript builds, packaged bundle regeneration with byte verification, Release solution build |
| `eng/test.ps1` | Four .NET test hosts (`--no-build`) and TypeScript package tests |
| `eng/check.ps1` | Fast gate: restore, build, test, `bun run check`, source typechecks |
| `eng/format.ps1` | Explicit mutation: Autoformat C# normalization, then Biome formatting (clean checkpoint required) |
| `eng/e2e.ps1` | Real Chromium against MinimalViewer on port 5101 (separate from the fast gate) |
| `eng/samples.ps1 [-DryRun] [-Detach] [-Stop] [-LogFile <p>] [-BindHost <ip>]` | Registry-driven sample launcher |
| `eng/package.ps1 -Version <v> [-Tag <t>]` | Version-matched candidate NuGet packages in `artifacts/nuget` |
| `eng/package-smoke.ps1 -Version <v>` | Isolated consumer validation of the five candidate packages |
| `eng/release-check.ps1 -Version <v> [-Tag <t>]` | Non-publishing candidate qualification |
| `eng/prepare-release.ps1 -Tag vX.X.X.X` | Tag and commit validation (no tag mutation, no push) |
| `eng/publish.ps1 -Version <v> [-Tag <t>] [-DryRun]` | Explicit NuGet publication of selected candidates (never part of checks) |
| `eng/public-api.ps1`, `eng/public-docs.ps1` | Public declaration and public documentation validation |
| `eng/benchmark.ps1` | Diagnostic: no benchmark projects are configured |
| `tooling/scripts/validate-samples-registry.ps1` | Sample registry validation (accepts disposable fixtures) |

Run commands from the repository root in PowerShell 7, for example `pwsh -File eng/check.ps1`.
