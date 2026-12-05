# Packs every IsPackable project under src/DotNet into artifacts/nuget for one explicit version.
# Requires a prior restore. Runs a version-matched Release build (which also regenerates the bundle), then packs
# with --no-build using identical properties. Only artifacts for the selected package IDs and version are replaced.
# Nothing is published, tagged or pushed.
[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$Version,
    [string]$Tag
)

. (Join-Path $PSScriptRoot 'common.ps1')
Set-Location -LiteralPath $RepositoryRoot

Require-Command dotnet
Add-Type -AssemblyName System.IO.Compression.FileSystem

$properties = Get-VersionProperties -Version $Version -Tag $Tag
$outputDirectory = Join-Path $RepositoryRoot 'artifacts/nuget'

Write-Step "Versioned build for package $($properties.PackageVersion)"
& (Join-Path $PSScriptRoot 'build.ps1') -Version $Version -Tag $Tag

$packable = @()
foreach ($project in (Get-SourceProjects)) {
    $isPackable = (& dotnet msbuild $project -nologo -property:Configuration=Release -getProperty:IsPackable | Select-Object -Last 1).Trim()
    if ($isPackable -ne 'true') {
        Write-Host "Skipping non-packable project: $project"
        continue
    }
    $packageId = (& dotnet msbuild $project -nologo -property:Configuration=Release -getProperty:PackageId | Select-Object -Last 1).Trim()
    $packable += [pscustomobject]@{ Project = $project; PackageId = $packageId }
}
if ($packable.Count -eq 0) { throw 'No packable projects were found under src/DotNet.' }

New-Item -ItemType Directory -Path $outputDirectory -Force | Out-Null

Write-Step 'Clearing prior artifacts for the selected package IDs and version only'
foreach ($item in $packable) {
    foreach ($extension in @('nupkg', 'snupkg')) {
        $prior = Join-Path $outputDirectory "$($item.PackageId).$($properties.PackageVersion).$extension"
        if (Test-Path -LiteralPath $prior) { Remove-Item -LiteralPath $prior -Force }
    }
}

Write-Step 'Packing (--no-build, identical version properties)'
foreach ($item in $packable) {
    Invoke-Native -FilePath 'dotnet' -Arguments (@(
            'pack', $item.Project,
            '--no-build', '--configuration', 'Release',
            '--output', $outputDirectory) + $properties.MSBuildArguments)
}

Write-Step 'Validating candidate package metadata'
$candidates = @()
foreach ($item in $packable) {
    $path = Join-Path $outputDirectory "$($item.PackageId).$($properties.PackageVersion).nupkg"
    if (-not (Test-Path -LiteralPath $path -PathType Leaf)) {
        throw "Expected candidate package was not produced: $path"
    }
    $zip = [System.IO.Compression.ZipFile]::OpenRead($path)
    try {
        $nuspec = $zip.Entries | Where-Object { $_.FullName -like '*.nuspec' } | Select-Object -First 1
        $reader = New-Object System.IO.StreamReader($nuspec.Open())
        [xml]$xml = $reader.ReadToEnd()
        $reader.Dispose()
    }
    finally {
        $zip.Dispose()
    }
    $metadataId = $xml.package.metadata.id
    $metadataVersion = $xml.package.metadata.version
    if ($metadataId -ne $item.PackageId -or $metadataVersion -ne $properties.PackageVersion) {
        throw "Candidate metadata mismatch in $(Split-Path -Leaf $path): id '$metadataId' version '$metadataVersion'."
    }
    $candidates += $path
    Write-Host "Candidate: $path" -ForegroundColor Green
}

Write-Host "Packaging completed: $($candidates.Count) package(s) for version $($properties.PackageVersion)." -ForegroundColor Green
