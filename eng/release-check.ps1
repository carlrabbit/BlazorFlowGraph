# Non-publishing release-readiness qualification for a candidate version (for example 0.0.0-local).
# Runs: check -> versioned package -> package smoke -> real restore/build of every registered sample ->
# sample dry run -> public API declarations -> public documentation. Never publishes, tags or pushes.
[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$Version,
    [string]$Tag
)

. (Join-Path $PSScriptRoot 'common.ps1')
Set-Location -LiteralPath $RepositoryRoot

Import-Module (Join-Path $RepositoryRoot 'tooling/scripts/SampleRegistry.psm1') -Force

Write-Step 'Fast check'
& (Join-Path $PSScriptRoot 'check.ps1')

Write-Step "Versioned package candidates for $Version"
& (Join-Path $PSScriptRoot 'package.ps1') -Version $Version -Tag $Tag

Write-Step 'Package consumer smoke'
& (Join-Path $PSScriptRoot 'package-smoke.ps1') -Version $Version

Write-Step 'Registered sample restore and build (real, not dry-run)'
$registryPath = Join-Path $RepositoryRoot 'samples/SAMPLES.json'
$registryErrors = @(Test-SampleRegistry -RegistryPath $registryPath -RepositoryRoot $RepositoryRoot)
if ($registryErrors.Count -gt 0) { throw "Sample registry validation failed: $($registryErrors -join '; ')" }
Build-SampleProjects -Samples @(Get-SampleRegistry -RegistryPath $registryPath) -RepositoryRoot $RepositoryRoot

Write-Step 'Sample launcher dry run'
& (Join-Path $PSScriptRoot 'samples.ps1') -DryRun

Write-Step 'Public API declarations'
& (Join-Path $PSScriptRoot 'public-api.ps1')

Write-Step 'Public documentation'
& (Join-Path $PSScriptRoot 'public-docs.ps1')

Write-Host "Release check passed for $Version (non-publishing qualification)." -ForegroundColor Green
