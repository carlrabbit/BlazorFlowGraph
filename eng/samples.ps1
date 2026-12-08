# Foreground launcher for the single local sample host (samples/BlazorFlowGraph.Samples) on http://127.0.0.1:5100.
#   eng/samples.ps1 -DryRun   print the restore, build and run sequence and URL; creates nothing, needs no free port
#   eng/samples.ps1           restore, build, then run the built host in this console; Ctrl+C stops it
# Only the process this script starts is stopped. An occupied port fails before anything is built or started.
[CmdletBinding()]
param(
    [switch]$DryRun
)

. (Join-Path $PSScriptRoot 'common.ps1')
Set-Location -LiteralPath $RepositoryRoot

$builtAssembly = 'samples/BlazorFlowGraph.Samples/bin/Release/net10.0/BlazorFlowGraph.Samples.dll'

if ($DryRun) {
    Write-Step 'Dry run: nothing is restored, built, started or stopped'
    Write-Host '> dotnet restore BlazorFlowGraph.slnx'
    Write-Host '> dotnet build BlazorFlowGraph.slnx --no-restore --configuration Release   (via eng/build.ps1: fresh browser bundle first)'
    Write-Host "> dotnet $builtAssembly --urls $SampleHostUrl"
    Write-Host "Sample host URL: $SampleHostUrl/"
    return
}

Require-Command dotnet
Require-Command bun

Write-Step "Checking that port $SampleHostPort on 127.0.0.1 is free"
Assert-SampleHostPortFree

Write-Step 'Restoring and building (fresh browser bundle and solution, including the sample host)'
& (Join-Path $PSScriptRoot 'restore.ps1')
& (Join-Path $PSScriptRoot 'build.ps1')

$assemblyPath = Join-Path $RepositoryRoot $builtAssembly
if (-not (Test-Path -LiteralPath $assemblyPath -PathType Leaf)) {
    throw "Sample host was not built: $builtAssembly"
}


Write-Step "Sample host: $SampleHostUrl/ (Ctrl+C stops it)"
$hostProcess = $null
try {
    $hostProcess = Start-Process -FilePath 'dotnet' -ArgumentList @($assemblyPath, '--urls', $SampleHostUrl) -NoNewWindow -PassThru
    $hostProcess.WaitForExit()
    $exitCode = $hostProcess.ExitCode
    if ($exitCode -ne 0) { throw "Sample host exited with code $exitCode." }
}
finally {
    if ($hostProcess -and -not $hostProcess.HasExited) {
        Stop-Process -Id $hostProcess.Id -Force -ErrorAction SilentlyContinue
        Write-Host 'Stopped the sample host process started by this run.' -ForegroundColor Yellow
    }
}

