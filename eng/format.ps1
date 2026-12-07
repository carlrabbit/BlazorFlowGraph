# Explicit mutating formatter: the integrated Autoformat workflow for C# and Biome-supported sources.
# Preconditions: a clean committed Git checkpoint, the initialized Autoformat managed policy in .editorconfig
# and the adopted root biome.json (dotnet autoformat init --biome) with the exact project-local Biome 2.6.10.
# Order: restore and build for semantic context -> one Autoformat normalize over explicit eligible paths.
# No check-only mode and no standalone Biome write path. Markdown, guide, generated, vendor, trace and
# output paths are never selected. Nothing is committed here; review the diff and commit it explicitly.
[CmdletBinding()]
param(
    # Repository-relative source paths. Given paths are used exactly (no implicit scope expansion).
    # Omitted: every tracked eligible C# file (tests/package-smoke is a consumer template and is excluded)
    # and every tracked Biome-supported source.
    [string[]]$Path
)

. (Join-Path $PSScriptRoot 'common.ps1')
Set-Location -LiteralPath $RepositoryRoot

Require-Command git
Require-Command dotnet

# Excluded from every selection: Markdown, the guide tree and profile, generated bundles, artifacts,
# build outputs, traces, Playwright outputs and the GitHub issue templates (guide-managed YAML).
$excludedPattern = '(^|/)(\.guide/|\.guide-profile\.json$|artifacts/|\.agenttrace/|\.github/ISSUE_TEMPLATE/|bin/|obj/|dist/|node_modules/|coverage/)|^src/DotNet/.*/wwwroot/js/|tests/E2E/(test-results|playwright-report)/|\.tsbuildinfo$|\.(md|markdown)$'
$csharpPattern = '\.cs$'
$biomePattern = '\.(js|jsx|mjs|cjs|ts|tsx|mts|cts|json|jsonc|css|scss|html|ya?ml)$'

Write-Step 'Checking clean committed checkpoint'
$status = @(git status --porcelain)
if ($status.Count -gt 0) {
    throw "Formatting requires a clean committed checkpoint. Commit or stash your own changes first (uncommitted entries: $($status.Count))."
}

Write-Step 'Checking Autoformat managed policy and Biome adoption'
$policy = Join-Path $RepositoryRoot '.editorconfig'
if (-not (Select-String -LiteralPath $policy -Pattern '# autoformat profile:begin' -Quiet)) {
    throw 'Autoformat managed policy is not initialized in .editorconfig. Run "dotnet autoformat init", review and commit it first.'
}
if (-not (Test-Path -LiteralPath (Join-Path $RepositoryRoot 'biome.json') -PathType Leaf)) {
    throw 'The adopted Biome policy is missing (biome.json). Run "dotnet autoformat init --biome", review and commit it first.'
}

Write-Step 'Restore and build for semantic context (no bundle regeneration)'
Invoke-Native -FilePath 'dotnet' -Arguments @('restore', 'BlazorFlowGraph.slnx')
Invoke-Native -FilePath 'dotnet' -Arguments @('build', 'BlazorFlowGraph.slnx', '--no-restore', '--configuration', 'Release')

$tracked = @(git ls-files)
if ($Path) {
    $selected = @()
    foreach ($entry in $Path) {
        $normalized = $entry -replace '\\', '/'
        if ($tracked -notcontains $normalized) { throw "Not a tracked file: $entry" }
        if ($normalized -match $excludedPattern) { throw "Excluded from formatting: $entry" }
        if ($normalized -notmatch "$csharpPattern|$biomePattern") { throw "Not an Autoformat-supported source: $entry" }
        $selected += $normalized
    }
} else {
    $selected = @($tracked | Where-Object {
        ($_ -notmatch $excludedPattern) -and (
            ($_ -match $csharpPattern -and $_ -notlike 'tests/package-smoke/*') -or $_ -match $biomePattern
        )
    })
}
if ($selected.Count -eq 0) { throw 'No eligible paths selected for Autoformat normalization.' }

Write-Step "Autoformat normalization ($($selected.Count) file(s), integrated C# and Biome-supported sources)"
Invoke-Native -FilePath 'dotnet' -Arguments (@('autoformat', 'normalize') + $selected + @('--no-restore'))

$changed = @(git status --porcelain)
Write-Host "Formatting completed. Changed entries: $($changed.Count). Review the diff and commit it explicitly." -ForegroundColor Green
