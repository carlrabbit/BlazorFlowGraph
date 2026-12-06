# Validates the sample registry (samples/SAMPLES.json by default) without starting anything.
# -RegistryPath and -RepositoryRoot allow disposable fixtures to be validated as negative tests.
[CmdletBinding()]
param(
    [string]$RegistryPath,
    [string]$RepositoryRoot
)

$ErrorActionPreference = 'Stop'
$repositoryRootResolved = if ($RepositoryRoot) { $RepositoryRoot } else { Split-Path -Parent (Split-Path -Parent $PSScriptRoot) }
$registryResolved = if ($RegistryPath) { $RegistryPath } else { Join-Path $repositoryRootResolved 'samples/SAMPLES.json' }

Import-Module (Join-Path $PSScriptRoot 'SampleRegistry.psm1') -Force

$errors = @(Test-SampleRegistry -RegistryPath $registryResolved -RepositoryRoot $repositoryRootResolved)
if ($errors.Count -gt 0) {
    [Console]::Error.WriteLine('Sample registry validation failed:')
    foreach ($message in $errors) {
        [Console]::Error.WriteLine("- $message")
    }
    exit 1
}

Write-Host "Sample registry validation passed ($registryResolved)." -ForegroundColor Green
exit 0
