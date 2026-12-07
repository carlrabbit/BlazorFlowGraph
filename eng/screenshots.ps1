# Explicit review-pack capture for the single sample host. Not part of check or the default E2E smoke.
#   eng/screenshots.ps1                 full pack: gallery plus all 14 scenario IDs (18 PNGs)
#   eng/screenshots.ps1 -Scenario <id>  one scenario only; an unknown ID fails before anything is started or changed
# Output: artifacts/screenshots/<run-id>/ (images/, results/, README.md manifest) and, on complete success only,
# artifacts/screenshots/<run-id>.zip. Both are ignored by Git. A failed run is marked incomplete and exits non-zero.
[CmdletBinding()]
param(
    [string]$Scenario
)

. (Join-Path $PSScriptRoot 'common.ps1')
Set-Location -LiteralPath $RepositoryRoot

# Binding scenario identifiers (docs/specs/sample-host-and-review.md). Must match tests/E2E/capture/scenarios.ts.
$ScenarioImages = [ordered]@{
    'minimal'           = @('minimal.png')
    'linear'            = @('linear.png')
    'branching'         = @('branching.png')
    'grouped'           = @('grouped.png')
    'supporting-inputs' = @('supporting-inputs.png')
    'incremental'       = @('incremental-before.png', 'incremental-after.png')
    'semantic'          = @('semantic.png')
    'dense'             = @('dense.png')
    'path-context'      = @('path-context.png')
    'diagnostics'       = @('diagnostics.png')
    'themes'            = @('themes-light.png', 'themes-dark.png', 'themes-high-contrast.png')
    'search-context'    = @('search-context.png')
    'change-states'     = @('change-states.png')
    'layout'            = @('layout.png')
}

if ($PSBoundParameters.ContainsKey('Scenario') -and -not $ScenarioImages.Contains($Scenario)) {
    throw "Unknown scenario '$Scenario'. Valid IDs: $($ScenarioImages.Keys -join ', ')."
}

Require-Command dotnet
Require-Command bun
Require-Command git

$commit = (git rev-parse HEAD).Trim()
$shortCommit = $commit.Substring(0, 7)
$dirty = @(git status --porcelain).Count -gt 0
$stamp = (Get-Date).ToUniversalTime().ToString('yyyyMMdd\THHmmss\Z')
$runId = "$stamp-$shortCommit" + $(if ($dirty) { '-dirty' } else { '' })
$screenshotRoot = Join-Path $RepositoryRoot 'artifacts/screenshots'
$runDirectory = Join-Path $screenshotRoot $runId
if (Test-Path -LiteralPath $runDirectory) { throw "Run directory already exists: $runDirectory" }
$commandText = if ($PSBoundParameters.ContainsKey('Scenario')) { "eng/screenshots.ps1 -Scenario $Scenario" } else { 'eng/screenshots.ps1' }

Write-Step 'Restoring and building (fresh browser bundle and solution, including the sample host)'
& (Join-Path $PSScriptRoot 'restore.ps1')
& (Join-Path $PSScriptRoot 'build.ps1')

Write-Step "Checking that port $SampleHostPort on 127.0.0.1 is free"
Assert-SampleHostPortFree

Write-Step 'Installing capture dependencies (frozen lockfile) and Chromium'
Initialize-BrowserTests

New-Item -ItemType Directory -Path $runDirectory | Out-Null
$env:SCREENSHOT_RUN_DIR = $runDirectory
if ($PSBoundParameters.ContainsKey('Scenario')) { $env:SCREENSHOT_SCENARIO = $Scenario } else { Remove-Item Env:SCREENSHOT_SCENARIO -ErrorAction SilentlyContinue }

Write-Step "Capturing review pack $runId"
$captureExit = 0
Push-Location -LiteralPath (Join-Path $RepositoryRoot 'tests/E2E')
try {
    & bun x playwright test --config playwright.capture.config.ts --trace off
    $captureExit = $LASTEXITCODE
}
finally {
    Pop-Location
    Remove-Item Env:SCREENSHOT_RUN_DIR -ErrorAction SilentlyContinue
    Remove-Item Env:SCREENSHOT_SCENARIO -ErrorAction SilentlyContinue
}

# Expected captures for this run, then the recorded results written by the capture tests.
$expected = [ordered]@{}
if ($PSBoundParameters.ContainsKey('Scenario')) { $expected[$Scenario] = $ScenarioImages[$Scenario] } else { $expected['gallery'] = @('gallery.png'); foreach ($key in $ScenarioImages.Keys) { $expected[$key] = $ScenarioImages[$key] } }
$rows = New-Object System.Collections.Generic.List[string]
$problems = New-Object System.Collections.Generic.List[string]
$imageCount = 0
foreach ($id in $expected.Keys) {
    $resultPath = Join-Path $runDirectory "results/$id.json"
    if (-not (Test-Path -LiteralPath $resultPath)) {
        $problems.Add("${id}: no capture record was written")
        $rows.Add("| $id | — | — | — | — | — | — | NOT CAPTURED |")
        continue
    }
    $record = Get-Content -LiteralPath $resultPath -Raw | ConvertFrom-Json
    if ($record.status -ne 'complete') { $problems.Add("${id}: $($record.error)") }
    foreach ($image in $record.images) {
        $imageCount++
        $cells = @(
            $id,
            "[$($image.file -replace '^images/','')]($($image.file))",
            $image.route,
            $image.renderPath,
            $image.state,
            $image.expected,
            "$($image.observed) ($($image.width)x$($image.height), $($image.bytes) bytes)",
            $record.status
        )
        $rows.Add('| ' + ($cells -join ' | ') + ' |')
    }
    if ($record.status -ne 'complete') {
        $rows.Add("| $id | — | — | — | — | — | $(($record.error -replace '\|','/' -replace "`r?`n",' ')) | FAILED |")
    }
}

$expectedImages = ($expected.Values | ForEach-Object { $_.Count } | Measure-Object -Sum).Sum
if ($captureExit -ne 0) { $problems.Add("Playwright exited with code $captureExit") }
if ($imageCount -ne $expectedImages) { $problems.Add("expected $expectedImages PNG(s), captured $imageCount") }
$complete = $problems.Count -eq 0
$status = if ($complete) { 'COMPLETE' } else { 'INCOMPLETE' }

$readme = @(
    "# Review pack $runId",
    '',
    "- Status: **$status**",
    "- Commit: ``$commit``",
    "- Working tree dirty: $($dirty.ToString().ToLower())",
    "- Command: ``$commandText``",
    '- Viewport: 1440x1000, device scale 1, reduced motion, light colour scheme, fonts awaited',
    "- Host: $SampleHostUrl (single sample host)",
    "- PNG count: $imageCount of $expectedImages expected",
    '- Live captures show the Interactive Server DataflowGraph; static theme previews are renderSnapshotToSvg output and are not live graphs.',
    '',
    '| Scenario | Image | Route | Render path | State | Expected content | Observed | Status |',
    '|---|---|---|---|---|---|---|---|'
) + $rows
if ($problems.Count -gt 0) {
    $readme += ''
    $readme += '## Problems'
    $readme += $problems | ForEach-Object { "- $_" }
}
Set-Content -LiteralPath (Join-Path $runDirectory 'README.md') -Value $readme -Encoding utf8

if (-not $complete) {
    Write-Host "Review pack $runId is INCOMPLETE; diagnostics kept in $runDirectory. No archive was created." -ForegroundColor Red
    $problems | ForEach-Object { Write-Host "  - $_" -ForegroundColor Red }
    exit 1
}

$archive = "$runDirectory.zip"
Compress-Archive -LiteralPath $runDirectory -DestinationPath $archive -CompressionLevel Optimal
$archiveItem = Get-Item -LiteralPath $archive
Write-Host "Review pack COMPLETE: $($archiveItem.FullName)" -ForegroundColor Green
Write-Host "  PNG count: $imageCount; archive size: $($archiveItem.Length) bytes; run directory: $runDirectory"


