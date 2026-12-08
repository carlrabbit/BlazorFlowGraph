# Engineering

The development platform is Windows 11 with PowerShell 7, Git, the .NET 10 SDK resolved from `global.json`, TUnit/MTP, Bun, Biome, Playwright Chromium and the operator-installed local Workbench (Autoformat and AgentTrace). Visual Studio, WSL, Bash, Node and hosted Actions workflows are not required.

## Command authority

- [Windows command contract](engineering/windows-command-contract.md) — canonical executable command contract (`eng/*.ps1`).
- [Command inventory](engineering/command-contract.md) — forwarder listing the supported commands.
- [Workbench](engineering/workbench.md) — mandatory session, trace and formatting operations.
- [M0012](milestones/M0012-windows-local-rebaseline.md) — the Windows-local migration that established these commands.
- [TypeScript tools](engineering/typescript-tools.md) — Bun, Biome and tsc configuration.

Run commands from the repository root in PowerShell 7:

```powershell
pwsh -File eng/restore.ps1
pwsh -File eng/check.ps1        # fast local gate
pwsh -File eng/e2e.ps1          # real Chromium against the sample host (separate from check)
pwsh -File eng/screenshots.ps1  # explicit review screenshot pack (separate from check)
dotnet autoformat normalize     # explicit mutation (integrated Autoformat); requires a clean committed checkpoint, no wrapper script
pwsh -File eng/release-check.ps1 -Version 0.0.0-local   # non-publishing candidate qualification
```

Fast local checks and focused affected-code validation are distinct from explicit E2E and release qualification. There is no hosted CI, no tag-triggered or automatic publishing, and no competing C# formatter. Publication is only through the explicit `eng/publish.ps1`. See [guardrails](GUARDRAILS.md) and [public docs](PUBLIC-DOCS.md).
