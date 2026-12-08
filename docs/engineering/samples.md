# Samples Engineering

## Purpose

Define canonical engineering command routing for the repository sample host.

## Canonical commands

```powershell
pwsh -File eng/samples.ps1              # foreground launch of the single sample host
pwsh -File eng/samples.ps1 -DryRun      # print the restore, build and run plan; no mutation
pwsh -File eng/screenshots.ps1          # explicit review screenshot pack (not part of check)
```

`eng/samples.ps1` restores and builds the solution, which includes the sample host, and runs the built host with an explicit `--urls http://127.0.0.1:5100`. It checks port 5100 before restore or build. It stops only the process it launched, on Ctrl+C or when the host exits.

## Release-check integration

`eng/release-check.ps1 <version>` builds the sample host through the solution during `eng/check.ps1` and `eng/build.ps1`, then runs the sample plan without starting anything:

```powershell
pwsh -File eng/samples.ps1 -DryRun
```

## Authority

This document is authoritative for engineering sample command routing. The product contract for routes, scenarios and screenshots is [sample host and review](../specs/sample-host-and-review.md).

## Document Contract

Update this document when sample command behavior or release-check integration changes.
