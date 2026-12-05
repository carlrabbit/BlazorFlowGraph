# Validates the five local candidate packages as a real consumer.
# The consumer is a disposable project under the temp directory with an isolated NuGet global packages folder.
# BlazorFlowGraph.* packages resolve only from the local candidate folder (package source mapping); other
# dependencies resolve from nuget.org. The Blazor package must contain the exact generated browser bundle.
# Nothing is published. The temporary consumer and its package cache are removed on exit.
[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$Version
)

. (Join-Path $PSScriptRoot 'common.ps1')
Set-Location -LiteralPath $RepositoryRoot

Require-Command dotnet
Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem

$expectedPackages = @(
    'BlazorFlowGraph.Blazor',
    'BlazorFlowGraph.Protocol',
    'BlazorFlowGraph.Semantics',
    'BlazorFlowGraph.Projection',
    'BlazorFlowGraph.Diffing'
)

$packageVersion = Get-NormalizedPackageVersion -Version $Version
$candidateDirectory = Join-Path $RepositoryRoot 'artifacts/nuget'

Write-Step "Checking the five candidate packages for version $packageVersion"
$missing = @()
foreach ($packageId in $expectedPackages) {
    $path = Join-Path $candidateDirectory "$packageId.$packageVersion.nupkg"
    if (-not (Test-Path -LiteralPath $path -PathType Leaf)) { $missing += $path }
}
if ($missing.Count -gt 0) {
    $missing | ForEach-Object { [Console]::Error.WriteLine("Missing package artifact: $_") }
    throw "Run eng/package.ps1 -Version $Version first; package versions must match."
}

$blazorPackage = Join-Path $candidateDirectory "BlazorFlowGraph.Blazor.$packageVersion.nupkg"
$zip = [System.IO.Compression.ZipFile]::OpenRead($blazorPackage)
try {
    $bundleEntry = $zip.Entries | Where-Object {
        $_.FullName -like 'staticwebassets/*js/dataflow-visualizer.js'
    } | Select-Object -First 1
    if (-not $bundleEntry) {
        throw "Missing static web asset in $(Split-Path -Leaf $blazorPackage): no staticwebassets dataflow-visualizer.js entry."
    }
    $stream = $bundleEntry.Open()
    $memory = New-Object System.IO.MemoryStream
    $stream.CopyTo($memory)
    $stream.Dispose()
    $packagedHash = [BitConverter]::ToString([System.Security.Cryptography.SHA256]::HashData($memory.ToArray())).Replace('-', '')
}
finally {
    $zip.Dispose()
}

$generatedBundle = Join-Path $RepositoryRoot $PackagedBundleDestination
$generatedHash = (Get-FileHash -LiteralPath $generatedBundle -Algorithm SHA256).Hash
if ($packagedHash -ne $generatedHash) {
    throw "Packaged static asset ($($bundleEntry.FullName)) does not match the current generated bundle. Run eng/build.ps1."
}
Write-Host "Static web asset $($bundleEntry.FullName) matches the generated bundle (SHA256 $generatedHash)." -ForegroundColor Green

$smokeRoot = Join-Path ([IO.Path]::GetTempPath()) ('bfg-package-smoke-' + [guid]::NewGuid().ToString('N'))
$previousPackagesFolder = $env:NUGET_PACKAGES
try {
    $consumer = Join-Path $smokeRoot 'Consumer'
    $cache = Join-Path $smokeRoot 'nuget-global-packages'
    New-Item -ItemType Directory -Path $consumer -Force | Out-Null

    $nugetConfig = @"
<?xml version="1.0" encoding="utf-8"?>
<configuration>
  <packageSources>
    <clear />
    <add key="local-candidate" value="$candidateDirectory" />
    <add key="nuget.org" value="https://api.nuget.org/v3/index.json" />
  </packageSources>
  <packageSourceMapping>
    <packageSource key="local-candidate">
      <package pattern="BlazorFlowGraph.*" />
    </packageSource>
    <packageSource key="nuget.org">
      <package pattern="*" />
    </packageSource>
  </packageSourceMapping>
</configuration>
"@
    Set-Content -LiteralPath (Join-Path $consumer 'NuGet.Config') -Value $nugetConfig -Encoding UTF8

    Invoke-Native -FilePath 'dotnet' -Arguments @('new', 'console', '--name', 'Consumer', '--output', $consumer, '--framework', 'net10.0', '--force')
    Copy-Item -LiteralPath (Join-Path $RepositoryRoot 'tests/package-smoke/consumer-program.cs') -Destination (Join-Path $consumer 'Program.cs') -Force

    $env:NUGET_PACKAGES = $cache
    Push-Location -LiteralPath $consumer
    try {
        Invoke-Native -FilePath 'dotnet' -Arguments @('add', 'Consumer.csproj', 'package', 'BlazorFlowGraph.Blazor', '--version', $packageVersion)
        # Reference the packages Blazor does not pull in transitively so that every
        # candidate package is restored from the local source, not just the closure.
        Invoke-Native -FilePath 'dotnet' -Arguments @('add', 'Consumer.csproj', 'package', 'BlazorFlowGraph.Projection', '--version', $packageVersion)
        Invoke-Native -FilePath 'dotnet' -Arguments @('add', 'Consumer.csproj', 'package', 'BlazorFlowGraph.Semantics', '--version', $packageVersion)
        Invoke-Native -FilePath 'dotnet' -Arguments @('restore', 'Consumer.csproj', '--configfile', 'NuGet.Config')
        Invoke-Native -FilePath 'dotnet' -Arguments @('build', 'Consumer.csproj', '--no-restore', '--configuration', 'Release')
        Invoke-Native -FilePath 'dotnet' -Arguments @('run', '--no-build', '--configuration', 'Release', '--project', 'Consumer.csproj')
    }
    finally {
        Pop-Location
    }

    foreach ($packageId in $expectedPackages) {
        if (-not (Test-Path -LiteralPath (Join-Path $cache "$($packageId.ToLowerInvariant())/$packageVersion"))) {
            throw "Consumer did not resolve $packageId $packageVersion from the isolated cache."
        }
    }
}
finally {
    $env:NUGET_PACKAGES = $previousPackagesFolder
    if (Test-Path -LiteralPath $smokeRoot) {
        Remove-Item -LiteralPath $smokeRoot -Recurse -Force
    }
}

Write-Host "Package smoke validation passed for version $packageVersion." -ForegroundColor Green
