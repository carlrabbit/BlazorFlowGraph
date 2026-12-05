# Declaration stub: every packable source project needs an intentional baseline declaration at
# tests/package-smoke/public-api/<PackageId>.txt whose header is exactly "PackageId: <PackageId>".
# This is not an API compatibility checker.
[CmdletBinding()]
param()

. (Join-Path $PSScriptRoot 'common.ps1')
Set-Location -LiteralPath $RepositoryRoot

Require-Command dotnet

$baselineDirectory = Join-Path $RepositoryRoot 'tests/package-smoke/public-api'
if (-not (Test-Path -LiteralPath $baselineDirectory -PathType Container)) {
    throw 'Missing baseline directory: tests/package-smoke/public-api'
}

$missing = @()
foreach ($project in (Get-SourceProjects)) {
    $isPackable = (& dotnet msbuild $project -nologo -property:Configuration=Release -getProperty:IsPackable | Select-Object -Last 1).Trim()
    if ($LASTEXITCODE -ne 0) { throw "msbuild failed for $project" }
    if ($isPackable -ne 'true') { continue }

    $packageId = (& dotnet msbuild $project -nologo -property:Configuration=Release -getProperty:PackageId | Select-Object -Last 1).Trim()
    if ($LASTEXITCODE -ne 0) { throw "msbuild failed for $project" }

    $baseline = Join-Path $baselineDirectory "$packageId.txt"
    if (-not (Test-Path -LiteralPath $baseline -PathType Leaf)) {
        $missing += "Missing public API baseline declaration: tests/package-smoke/public-api/$packageId.txt"
        continue
    }
    if (-not (Select-String -LiteralPath $baseline -Pattern "^PackageId: $([regex]::Escape($packageId))$" -Quiet)) {
        $missing += "Baseline declaration must include exact package id header 'PackageId: $packageId': $baseline"
    }
}

if ($missing.Count -gt 0) {
    $missing | ForEach-Object { [Console]::Error.WriteLine($_) }
    throw 'Public API validation failed. Add or update baseline declaration files in tests/package-smoke/public-api/.'
}

Write-Host 'Public API baseline declaration validation passed.' -ForegroundColor Green
