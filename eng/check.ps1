# Canonical fast local validation: restore -> build -> test -> Biome check -> per-source-package typecheck.
# Does not normalize C#, publish, run E2E or package. It regenerates the packaged browser bundle by design.
# Any failing step stops the command with a non-zero exit code.
[CmdletBinding()]
param()

. (Join-Path $PSScriptRoot 'common.ps1')
Set-Location -LiteralPath $RepositoryRoot

Require-Command bun

& (Join-Path $PSScriptRoot 'restore.ps1')
& (Join-Path $PSScriptRoot 'build.ps1')
& (Join-Path $PSScriptRoot 'test.ps1')

Write-Step 'Biome check (TypeScript, JavaScript, JSON)'
Invoke-Native -FilePath 'bun' -Arguments @('run', 'check')

Write-Step 'TypeScript typecheck for source packages'
foreach ($directory in (Get-TypeScriptPackageDirectories)) {
    Invoke-Native -FilePath 'bun' -Arguments @('run', '--cwd', $directory, 'typecheck')
}

Write-Host 'Check completed.' -ForegroundColor Green
