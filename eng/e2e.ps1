# Real-browser integration check: Chromium (via the existing Playwright package) against MinimalViewer on port 5101.
# Explicitly separate from fast checks. Restores root .NET and Bun dependencies, then builds a fresh browser bundle
# and the sample.
# Playwright's webServer owns the sample process; a pre-existing listener on the port is a clear failure.
[CmdletBinding()]
param()

. (Join-Path $PSScriptRoot 'common.ps1')
Set-Location -LiteralPath $RepositoryRoot

Require-Command dotnet
Require-Command bun

$e2eDirectory = Join-Path $RepositoryRoot 'tests/E2E'
$port = 5101
$bindAddress = '127.0.0.1'

Write-Step 'Restoring root .NET and Bun dependencies'
& (Join-Path $PSScriptRoot 'restore.ps1')

Write-Step 'Fresh browser bundle and solution build'
& (Join-Path $PSScriptRoot 'build.ps1')

Write-Step 'Restoring and building the MinimalViewer sample (outside the solution)'
$sampleProject = Join-Path $RepositoryRoot 'samples/MinimalViewer/MinimalViewer.csproj'
Invoke-Native -FilePath 'dotnet' -Arguments @('restore', $sampleProject)
Invoke-Native -FilePath 'dotnet' -Arguments @('build', $sampleProject, '--no-restore', '--configuration', 'Release')

Write-Step "Checking that port $port is free on $bindAddress"
$listener = $null
try {
    $listener = [System.Net.Sockets.TcpListener]::new([System.Net.IPAddress]::Parse($bindAddress), $port)
    $listener.Start()
}
catch {
    throw "Port $port on $bindAddress is already in use. Stop the process that owns it; the E2E run will not reuse or terminate it."
}
finally {
    if ($listener) { $listener.Stop() }
}

Push-Location -LiteralPath $e2eDirectory
try {
    Write-Step 'Installing E2E dependencies (frozen lockfile)'
    Invoke-Native -FilePath 'bun' -Arguments @('install', '--frozen-lockfile')

    Write-Step 'Ensuring Chromium for Playwright'
    Invoke-Native -FilePath 'bun' -Arguments @('x', 'playwright', 'install', 'chromium')

    Write-Step 'Running real-browser E2E (trace off)'
    Invoke-Native -FilePath 'bun' -Arguments @('run', 'test', '--trace', 'off')
}
finally {
    Pop-Location
}

Write-Host 'E2E completed.' -ForegroundColor Green
