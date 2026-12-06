# Builds the TypeScript packages, regenerates the packaged browser bundle and builds the .NET solution (Release).
# Requires a prior eng/restore.ps1. The packaged bundle is always regenerated and byte-verified; it is a
# derived build artifact, not source formatting, and a failed bundle step fails the build.
[CmdletBinding()]
param(
    # Optional release-style version (for example 0.0.0-local). RELEASE_VERSION is honoured when omitted.
    [string]$Version,
    [string]$Tag
)

. (Join-Path $PSScriptRoot 'common.ps1')
Set-Location -LiteralPath $RepositoryRoot

Require-Command dotnet
Require-Command bun

if (-not $Version -and $env:RELEASE_VERSION) { $Version = $env:RELEASE_VERSION }
$versionArguments = @()
if ($Version) {
    $properties = Get-VersionProperties -Version $Version -Tag $Tag
    $versionArguments = $properties.MSBuildArguments
    Write-Step "Release-style build: package $($properties.PackageVersion), assembly $($properties.AssemblyVersion), informational $($properties.InformationalVersion)"
}

Write-Step 'Building TypeScript packages in dependency order'
foreach ($package in $TypeScriptBuildOrder) {
    Invoke-Native -FilePath 'bun' -Arguments @('run', '--cwd', "src/TypeScript/packages/$package", 'build')
}

Write-Step 'Regenerating packaged browser bundle'
$bundleSource = Join-Path $RepositoryRoot $PackagedBundleSource
$bundleDestination = Join-Path $RepositoryRoot $PackagedBundleDestination
if (-not (Test-Path -LiteralPath $bundleSource -PathType Leaf)) {
    throw "Browser bundle was not produced: $PackagedBundleSource"
}
Copy-Item -LiteralPath $bundleSource -Destination $bundleDestination -Force

$sourceHash = (Get-FileHash -LiteralPath $bundleSource -Algorithm SHA256).Hash
$destinationHash = (Get-FileHash -LiteralPath $bundleDestination -Algorithm SHA256).Hash
if ($sourceHash -ne $destinationHash) {
    throw "Packaged browser bundle does not match the fresh host output (source $sourceHash, packaged $destinationHash)."
}
Write-Host "Packaged bundle $PackagedBundleDestination matches fresh host output (SHA256 $sourceHash)." -ForegroundColor Green

Write-Step 'Building .NET solution (Release, --no-restore)'
Invoke-Native -FilePath 'dotnet' -Arguments (@('build', 'BlazorFlowGraph.slnx', '--no-restore', '--configuration', 'Release') + $versionArguments)

Write-Host 'Build completed.' -ForegroundColor Green
