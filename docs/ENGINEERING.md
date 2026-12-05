# Engineering

The target development platform is Windows 11 with PowerShell 7, Git, .NET 10 SDK, TUnit/MTP, Bun, Biome and the local Workbench (Autoformat and AgentTrace). Visual Studio is not required. Hosted Actions workflows have been removed from the migration branch.

## Command authority

- [Windows target command contract](engineering/windows-command-contract.md) — binding M0012 migration design, not yet executable at planning time.
- [M0012](milestones/M0012-windows-local-rebaseline.md) — migration scope, verification, transition and completion obligations.
- [Workbench](engineering/workbench.md) — mandatory execution operations.
- [Legacy command inventory](engineering/command-contract.md) — existing Bash substrate, retained only until replaced.
- [TypeScript tools](engineering/typescript-tools.md) — Bun/Biome/tsc configuration and migration history.

The existing Bash launchers and older subordinate engineering pages describe the pre-migration implementation. M0012's target supersedes their conflicting command paths, CI policy and release/format sequencing. Implementation synchronizes actual paths and removes superseded guidance; do not run nonexistent PowerShell scripts before migration.

Fast local checks and focused affected-code validation are distinct from explicit E2E and release qualification. No hosted CI, automatic publishing or competing C# formatter. See [guardrails](GUARDRAILS.md) and [public docs](PUBLIC-DOCS.md).
