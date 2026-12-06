# Explicit, separate NuGet publication of the selected candidate packages only. Never part of eng/check.ps1 or
# eng/release-check.ps1. Requires NUGET_API_KEY in the local environment, a prior eng/package.ps1 for the version
# and successful eng/prepare-release.ps1 for the matching tag on the current commit.
# -DryRun validates the candidate set and prints the exact push arguments with the key redacted; it needs no
# credentials and performs no network push. Do not run without -DryRun unless publication is explicitly authorized.
[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$Version,
    [string]$Tag,
    [switch]$DryRun
)

. (Join-Path $PSScriptRoot 'common.ps1')
Set-Location -LiteralPath $RepositoryRoot

Require-Command dotnet

$properties = Get-VersionProperties -Version $Version -Tag $Tag
# The release tag follows the original release version (four-segment convention, for example v1.2.3.0), never the
# normalized NuGet package version (1.2.3). An explicit tag must agree with the requested version exactly.
$expectedTag = "v$Version"
if ($Tag -and $Tag -cne $expectedTag) {
    throw "Release tag '$Tag' does not agree with requested version '$Version' (expected '$expectedTag')."
}
$releaseTag = $expectedTag
$candidateDirectory = Join-Path $RepositoryRoot 'artifacts/nuget'
$packageIds = @(
    'BlazorFlowGraph.Blazor',
    'BlazorFlowGraph.Protocol',
    'BlazorFlowGraph.Semantics',
    'BlazorFlowGraph.Projection',
    'BlazorFlowGraph.Diffing'
)

Write-Host "Release tag for version $Version is $expectedTag (package version $($properties.PackageVersion))." -ForegroundColor DarkGray
Write-Step "Selecting candidate packages for version $($properties.PackageVersion)"
$selected = @()
foreach ($packageId in $packageIds) {
    $path = Join-Path $candidateDirectory "$packageId.$($properties.PackageVersion).nupkg"
    if (-not (Test-Path -LiteralPath $path -PathType Leaf)) {
        throw "Missing candidate artifact: $path. Run eng/package.ps1 -Version $Version first."
    }
    $selected += $path
}

# Every selected artifact must declare its own package ID and the expected package version before any push.
Write-Step "Validating identity of $($selected.Count) selected artifact(s)"
foreach ($index in 0..($packageIds.Count - 1)) {
    $identity = Read-NupkgIdentity -Path $selected[$index]
    if ($identity.Id -cne $packageIds[$index] -or $identity.Version -cne $properties.PackageVersion) {
        throw "Candidate identity mismatch in $(Split-Path -Leaf $selected[$index]): id '$($identity.Id)' version '$($identity.Version)'; expected id '$($packageIds[$index])' version '$($properties.PackageVersion)'."
    }
}

if (-not $DryRun) {
    if (-not $env:NUGET_API_KEY) {
        throw 'NUGET_API_KEY must be set in the local environment for publication.'
    }
    Write-Step "Verifying preparation for $releaseTag on the current commit"
    & (Join-Path $PSScriptRoot 'prepare-release.ps1') -Tag $releaseTag
}

$commonArguments = @('--source', 'https://api.nuget.org/v3/index.json', '--skip-duplicate')
foreach ($package in $selected) {
    if ($DryRun) {
        Write-Host "[dry-run] dotnet nuget push $package $($commonArguments -join ' ') --api-key <redacted>" -ForegroundColor Yellow
    }
    else {
        # The API key is passed directly and never echoed; Invoke-Native would print the argument list.
        & dotnet nuget push $package @commonArguments --api-key $env:NUGET_API_KEY
        if ($LASTEXITCODE -ne 0) { throw "Publication failed for $(Split-Path -Leaf $package) (exit $LASTEXITCODE)." }
    }
}

if ($DryRun) {
    Write-Host "Dry run: $($selected.Count) package(s) selected; nothing was pushed." -ForegroundColor Green
}
else {
    Write-Host "Published $($selected.Count) selected package(s)." -ForegroundColor Green
}
