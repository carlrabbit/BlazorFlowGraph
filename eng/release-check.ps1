# Non-publishing release-readiness qualification for a candidate version (for example 0.0.0-local).
# Runs: check (includes the real sample host build through the solution) -> versioned package -> package smoke ->
# sample launcher dry run -> public API declarations -> public documentation. Never publishes, tags or pushes.
[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$Version,
    [string]$Tag
)

. (Join-Path $PSScriptRoot 'common.ps1')
Set-Location -LiteralPath $RepositoryRoot

Write-Step 'Fast check'
& (Join-Path $PSScriptRoot 'check.ps1')

Write-Step "Versioned package candidates for $Version"
& (Join-Path $PSScriptRoot 'package.ps1') -Version $Version -Tag $Tag

Write-Step 'Package consumer smoke'
& (Join-Path $PSScriptRoot 'package-smoke.ps1') -Version $Version

Write-Step 'Sample host launcher dry run (single host; the real build ran in check)'
& (Join-Path $PSScriptRoot 'samples.ps1') -DryRun

Write-Step 'Public API declarations'
& (Join-Path $PSScriptRoot 'public-api.ps1')

Write-Step 'Public documentation'
& (Join-Path $PSScriptRoot 'public-docs.ps1')

Write-Host "Release check passed for $Version (non-publishing qualification)." -ForegroundColor Green
