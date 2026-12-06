# Explicit mutating formatter. Autoformat is the only C# formatter (no check-only mode, no dotnet format).
# Preconditions: a clean committed Git checkpoint and the initialized Autoformat managed policy in .editorconfig.
# Order: restore and build for semantic context -> Autoformat normalization -> Biome formatting.
# Nothing is committed here; review the resulting diff and commit it explicitly.
[CmdletBinding()]
param(
    # Scoped C# paths (repository-relative). Omitted: every tracked C# file under src, samples and tests
    # that an SDK project owns (tests/package-smoke is a consumer template and is excluded).
    [string[]]$CSharpPath
)

. (Join-Path $PSScriptRoot 'common.ps1')
Set-Location -LiteralPath $RepositoryRoot

Require-Command git
Require-Command dotnet
Require-Command bun

Write-Step 'Checking clean committed checkpoint'
$status = @(git status --porcelain)
if ($status.Count -gt 0) {
    throw "Formatting requires a clean committed checkpoint. Commit or stash your own changes first (uncommitted entries: $($status.Count))."
}

Write-Step 'Checking Autoformat managed policy'
$policy = Join-Path $RepositoryRoot '.editorconfig'
if (-not (Select-String -LiteralPath $policy -Pattern '# autoformat profile:begin' -Quiet)) {
    throw 'Autoformat managed policy is not initialized in .editorconfig. Run "dotnet autoformat init", review and commit it first.'
}

Write-Step 'Restore and build for semantic context (no bundle regeneration)'
Invoke-Native -FilePath 'dotnet' -Arguments @('restore', 'BlazorFlowGraph.slnx')
Invoke-Native -FilePath 'dotnet' -Arguments @('build', 'BlazorFlowGraph.slnx', '--no-restore', '--configuration', 'Release')

if (-not $CSharpPath) {
    $CSharpPath = @(git ls-files -- '*.cs' | Where-Object { $_ -notlike 'tests/package-smoke/*' })
}
if ($CSharpPath.Count -eq 0) { throw 'No C# paths selected for Autoformat normalization.' }

Write-Step "Autoformat normalization ($($CSharpPath.Count) file(s))"
Invoke-Native -FilePath 'dotnet' -Arguments (@('autoformat', 'normalize') + $CSharpPath + @('--no-restore'))

Write-Step 'Biome formatting (TypeScript, JavaScript, JSON)'
Invoke-Native -FilePath 'bun' -Arguments @('run', 'format')

$changed = @(git status --porcelain)
Write-Host "Formatting completed. Changed entries: $($changed.Count). Review the diff and commit it explicitly." -ForegroundColor Green
