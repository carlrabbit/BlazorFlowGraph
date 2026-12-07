# Real-browser integration check: Chromium (through the existing Playwright package) against the single sample
# host on http://127.0.0.1:5100. Separate from the fast gate. Builds a fresh browser bundle and the solution
# (which includes the sample host) first. Playwright's webServer owns the host process; an occupied port fails.
[CmdletBinding()]
param()

. (Join-Path $PSScriptRoot 'common.ps1')
Set-Location -LiteralPath $RepositoryRoot

Require-Command dotnet
Require-Command bun

Write-Step 'Restoring root .NET and Bun dependencies'
& (Join-Path $PSScriptRoot 'restore.ps1')

Write-Step 'Fresh browser bundle and solution build (includes the sample host)'
& (Join-Path $PSScriptRoot 'build.ps1')

Write-Step "Checking that port $SampleHostPort on 127.0.0.1 is free"
Assert-SampleHostPortFree

Write-Step 'Installing E2E dependencies (frozen lockfile) and Chromium'
Initialize-BrowserTests

Write-Step 'Running real-browser E2E (trace off)'
Push-Location -LiteralPath (Join-Path $RepositoryRoot 'tests/E2E')
try {
    Invoke-Native -FilePath 'bun' -Arguments @('run', 'test', '--trace', 'off')
}
finally {
    Pop-Location
}

Write-Host 'E2E completed.' -ForegroundColor Green
