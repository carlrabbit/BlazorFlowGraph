# Shared helpers for BlazorFlowGraph Windows engineering commands (M0012).
# Dot-sourced by eng/*.ps1. Paths resolve from this script's location; every native
# command is invoked with an argument array and a non-zero exit code is fatal.
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$RepositoryRoot = Split-Path -Parent $PSScriptRoot

# Fixed TypeScript build order (dependencies first). Verified against workspace package.json dependencies.
$TypeScriptBuildOrder = @('protocol', 'runtime', 'layout', 'interop', 'renderer-svg', 'query', 'host')

$PackagedBundleSource = 'src/TypeScript/packages/host/dist/browser.iife.js'
$PackagedBundleDestination = 'src/DotNet/BlazorFlowGraph.Blazor/wwwroot/js/dataflow-visualizer.js'

function Write-Step {
    param([Parameter(Mandatory)][string]$Message)
    Write-Host "==> $Message" -ForegroundColor Cyan
}

function Require-Command {
    param([Parameter(Mandatory)][string]$Name)
    if (-not (Get-Command -Name $Name -CommandType Application -ErrorAction SilentlyContinue)) {
        throw "Required command not found on PATH: $Name. Install or repair the local tool; the Workbench and toolchain are not installed by these scripts."
    }
}

function Invoke-Native {
    param(
        [Parameter(Mandatory)][string]$FilePath,
        [string[]]$Arguments = @()
    )
    $display = (@($FilePath) + $Arguments) -join ' '
    Write-Host "> $display" -ForegroundColor DarkGray
    & $FilePath @Arguments
    $code = $LASTEXITCODE
    if ($code -ne 0) {
        throw "Command failed with exit code ${code}: $display"
    }
}

function Get-NormalizedPackageVersion {
    param([Parameter(Mandatory)][string]$Version)
    # NuGet drops a trailing zero revision segment (1.2.3.0 -> 1.2.3); prerelease labels are kept.
    $parts = $Version -split '-', 2
    $core = $parts[0]
    $segments = $core -split '\.'
    if ($segments.Count -eq 4 -and $segments[3] -eq '0') {
        $core = ($segments[0..2]) -join '.'
    }
    if ($parts.Count -eq 2) { return "$core-$($parts[1])" }
    return $core
}

function Get-VersionProperties {
    # Returns MSBuild property arguments for a release-style build or pack.
    # Local qualification uses 0.0.0-local; assembly/file versions are padded to four numeric segments.
    param(
        [Parameter(Mandatory)][string]$Version,
        [string]$Tag
    )
    if ($Version -notmatch '^\d+\.\d+\.\d+(\.\d+)?(-[0-9A-Za-z.-]+)?$') {
        throw "Version '$Version' is invalid. Use X.Y.Z, X.Y.Z.W or a prerelease such as 0.0.0-local."
    }
    $core = ($Version -split '-', 2)[0]
    $numeric = $core -split '\.'
    while ($numeric.Count -lt 4) { $numeric += '0' }
    $assemblyVersion = $numeric -join '.'
    $informational = if ($Tag) { $Tag } elseif ($env:RELEASE_TAG) { $env:RELEASE_TAG } else { $Version }
    $packageVersion = Get-NormalizedPackageVersion -Version $Version
    return [pscustomobject]@{
        Version            = $Version
        PackageVersion     = $packageVersion
        AssemblyVersion    = $assemblyVersion
        InformationalVersion = $informational
        MSBuildArguments   = @(
            "/p:Version=$Version",
            "/p:PackageVersion=$Version",
            "/p:AssemblyVersion=$assemblyVersion",
            "/p:FileVersion=$assemblyVersion",
            "/p:InformationalVersion=$informational"
        )
    }
}

function Read-NupkgIdentity {
    # Returns the id and version declared in a package's single root-level nuspec. Throws when the archive is
    # unreadable or does not contain exactly one root nuspec.
    param([Parameter(Mandatory)][string]$Path)
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    $zip = [System.IO.Compression.ZipFile]::OpenRead($Path)
    try {
        $nuspecEntries = @($zip.Entries | Where-Object { $_.FullName -like '*.nuspec' -and $_.FullName -notmatch '/' })
        if ($nuspecEntries.Count -ne 1) {
            throw "Package $(Split-Path -Leaf $Path) must contain exactly one root nuspec (found $($nuspecEntries.Count))."
        }
        $reader = New-Object System.IO.StreamReader($nuspecEntries[0].Open())
        try { [xml]$xml = $reader.ReadToEnd() }
        finally { $reader.Dispose() }
    }
    finally {
        $zip.Dispose()
    }
    return [pscustomobject]@{ Id = [string]$xml.package.metadata.id; Version = [string]$xml.package.metadata.version }
}

function Get-SourceProjects {
    # Deterministic list of project files under src/DotNet (relative paths with forward slashes).
    Get-ChildItem -LiteralPath (Join-Path $RepositoryRoot 'src/DotNet') -Filter '*.csproj' -Recurse -File |
        Sort-Object FullName |
        ForEach-Object { [IO.Path]::GetRelativePath($RepositoryRoot, $_.FullName) -replace '\\', '/' }
}

function Get-TypeScriptPackageDirectories {
    param([switch]$IncludeTests)
    $dirs = @(Get-ChildItem -LiteralPath (Join-Path $RepositoryRoot 'src/TypeScript/packages') -Directory | Sort-Object Name |
        ForEach-Object { "src/TypeScript/packages/$($_.Name)" })
    if ($IncludeTests) {
        $dirs += @(Get-ChildItem -LiteralPath (Join-Path $RepositoryRoot 'tests/TypeScript') -Directory | Sort-Object Name |
            ForEach-Object { "tests/TypeScript/$($_.Name)" })
    }
    return $dirs | Where-Object { Test-Path -LiteralPath (Join-Path $RepositoryRoot "$_/package.json") }
}

# Single local sample host (M0013): one project, one loopback endpoint. Shared by eng/samples.ps1,
# eng/e2e.ps1 and eng/screenshots.ps1; tests/E2E/shared/host.ts carries the same port and command.
$SampleHostProject = 'samples/BlazorFlowGraph.Samples/BlazorFlowGraph.Samples.csproj'
$SampleHostPort = 5100
$SampleHostUrl = "http://127.0.0.1:$SampleHostPort"

function Assert-SampleHostPortFree {
    # Fails clearly when the loopback port is taken. The listener is never reused or terminated.
    $listener = $null
    try {
        $listener = [System.Net.Sockets.TcpListener]::new([System.Net.IPAddress]::Parse('127.0.0.1'), $SampleHostPort)
        $listener.Start()
    }
    catch {
        throw "Port $SampleHostPort on 127.0.0.1 is already in use. Stop the process that owns it; the sample host will not reuse or terminate it."
    }
    finally {
        if ($listener) { $listener.Stop() }
    }
}

function Initialize-BrowserTests {
    # Frozen Bun install and Chromium for the existing tests/E2E Playwright package (outside the root workspace).
    Require-Command bun
    Push-Location -LiteralPath (Join-Path $RepositoryRoot 'tests/E2E')
    try {
        Invoke-Native -FilePath 'bun' -Arguments @('install', '--frozen-lockfile')
        Invoke-Native -FilePath 'bun' -Arguments @('x', 'playwright', 'install', 'chromium')
    }
    finally {
        Pop-Location
    }
}
