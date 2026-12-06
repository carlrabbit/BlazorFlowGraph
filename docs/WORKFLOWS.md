# Workflows

Hosted GitHub Actions CI and tag-triggered NuGet publishing have been removed. Local PowerShell engineering commands are the execution interface; see [Engineering](ENGINEERING.md) and the [Windows command contract](engineering/windows-command-contract.md). Local release qualification (`eng/release-check.ps1`) never publishes; publication is only the explicit `eng/publish.ps1`. No push or tag authorizes publication.

The files under docs/workflows were written for the retired hosted model. Their command routing has been rewritten to the `eng/*.ps1` commands, but references to `.github/workflows/*` describe removed YAML and are historical, not current workflow authority.
