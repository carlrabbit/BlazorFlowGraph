# Restores .NET solution dependencies and root Bun workspace dependencies.
# Sample projects are outside the solution and are restored by eng/samples.ps1 and eng/release-check.ps1.
[CmdletBinding()]
param()

. (Join-Path $PSScriptRoot 'common.ps1')
Set-Location -LiteralPath $RepositoryRoot

Require-Command dotnet
Require-Command bun

Write-Step 'Restoring .NET solution'
Invoke-Native -FilePath 'dotnet' -Arguments @('restore', 'BlazorFlowGraph.slnx')

Write-Step 'Installing root Bun workspace (frozen lockfile)'
Invoke-Native -FilePath 'bun' -Arguments @('install', '--frozen-lockfile')

Write-Host 'Restore completed.' -ForegroundColor Green
