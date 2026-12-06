# Runs the fast .NET test hosts (no build) and the TypeScript package test suites in deterministic order.
# Requires a current successful Release build (eng/build.ps1). Slow, E2E, package and benchmark paths are excluded.
[CmdletBinding()]
param()

. (Join-Path $PSScriptRoot 'common.ps1')
Set-Location -LiteralPath $RepositoryRoot

Require-Command dotnet
Require-Command bun

Write-Step '.NET test hosts (Release, --no-build)'
foreach ($name in @('Protocol', 'Diffing', 'Projection', 'Semantics')) {
    Invoke-Native -FilePath 'dotnet' -Arguments @(
        'run', '--no-build',
        '--project', "tests/DotNet/BlazorFlowGraph.$name.Tests",
        '--configuration', 'Release')
}

Write-Step 'TypeScript package tests'
foreach ($directory in (Get-TypeScriptPackageDirectories -IncludeTests)) {
    Invoke-Native -FilePath 'bun' -Arguments @('run', '--cwd', $directory, 'test')
}

Write-Host 'Tests completed.' -ForegroundColor Green
