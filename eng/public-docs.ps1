# Validates the required public documentation files and directories and forbids public-docs/README.md.
[CmdletBinding()]
param()

. (Join-Path $PSScriptRoot 'common.ps1')
Set-Location -LiteralPath $RepositoryRoot

$requiredFiles = @(
    'README.md',
    'docs/PUBLIC-DOCS.md',
    'public-docs/getting-started.md',
    'public-docs/installation.md',
    'public-docs/concepts.md',
    'public-docs/packages.md',
    'public-docs/samples.md',
    'public-docs/diagnostics.md',
    'public-docs/versioning.md',
    'public-docs/release-notes.md',
    'public-docs/nuget/package-readme.md'
)

$requiredDirectories = @(
    'public-docs/api',
    'public-docs/diagnostics',
    'public-docs/guides',
    'public-docs/nuget',
    'public-docs/samples',
    'public-docs/website'
)

$problems = @()
foreach ($file in $requiredFiles) {
    if (-not (Test-Path -LiteralPath $file -PathType Leaf)) { $problems += "Missing required public documentation file: $file" }
}
foreach ($directory in $requiredDirectories) {
    if (-not (Test-Path -LiteralPath $directory -PathType Container)) { $problems += "Missing required public documentation directory: $directory" }
}
if (Test-Path -LiteralPath 'public-docs/README.md' -PathType Leaf) {
    $problems += 'public-docs/README.md is not allowed. Use docs/PUBLIC-DOCS.md and named source files instead.'
}

if ($problems.Count -gt 0) {
    $problems | ForEach-Object { [Console]::Error.WriteLine($_) }
    throw 'Public documentation validation failed. Update docs/PUBLIC-DOCS.md and public-docs/.'
}

Write-Host 'Public documentation validation passed.' -ForegroundColor Green
