# Registry-driven launcher for every registered sample (samples/SAMPLES.json). Samples are HTTP-only on
# assigned ports; the sample index is port 5100 and links to every sample.
#
#   eng/samples.ps1 -DryRun            validate the registry and print the plan; start nothing, need no free ports
#   eng/samples.ps1                    foreground: build, launch all samples, clean owned processes on Ctrl+C/failure
#   eng/samples.ps1 -Detach            background: launch all samples and record owned process identities
#   eng/samples.ps1 -Stop              stop only the detached samples this launcher recorded (PID plus start time)
#
# Runtime state and logs are ignored and live under artifacts/samples. No process is ever stopped by name or port.
[CmdletBinding()]
param(
    [switch]$DryRun,
    [switch]$Detach,
    [switch]$Stop,
    # Optional transcript of launcher messages, appended to this file.
    [string]$LogFile,
    # Interface the samples bind to. Defaults to loopback; an explicit trusted alternative may be supplied.
    [string]$BindHost = '127.0.0.1'
)

. (Join-Path $PSScriptRoot 'common.ps1')
Set-Location -LiteralPath $RepositoryRoot
Import-Module (Join-Path $RepositoryRoot 'tooling/scripts/SampleRegistry.psm1') -Force

Require-Command dotnet

$stateDirectory = Join-Path $RepositoryRoot 'artifacts/samples'
$stateFile = Join-Path $stateDirectory 'state.json'
$logDirectory = Join-Path $stateDirectory 'logs'
$registryPath = Join-Path $RepositoryRoot 'samples/SAMPLES.json'
$indexPort = 5100
$readinessTimeoutSeconds = 90
$identityToleranceTicks = [int64]20000000 # two seconds, for Process.StartTime precision

function Write-Launcher {
    param([string]$Message, [string]$Color = 'White')
    Write-Host $Message -ForegroundColor $Color
    if ($LogFile) {
        $directory = Split-Path -Parent $LogFile
        if ($directory) { New-Item -ItemType Directory -Path $directory -Force | Out-Null }
        Add-Content -LiteralPath $LogFile -Value ("{0:o} {1}" -f (Get-Date).ToUniversalTime(), $Message)
    }
}

function Test-BindAddress {
    param([string]$Address)
    $parsed = $null
    if (-not [System.Net.IPAddress]::TryParse($Address, [ref]$parsed)) {
        throw "-BindHost must be an IP address such as 127.0.0.1, not '$Address'."
    }
}

function Test-PortAvailable {
    param([string]$Address, [int]$Port)
    $listener = $null
    try {
        $listener = [System.Net.Sockets.TcpListener]::new([System.Net.IPAddress]::Parse($Address), $Port)
        $listener.Start()
        return $true
    }
    catch {
        return $false
    }
    finally {
        if ($listener) { $listener.Stop() }
    }
}

function Get-OwnedProcess {
    # Returns the live process only when its PID and recorded start time both still match.
    param([Parameter(Mandatory)][object]$Record)
    $process = Get-Process -Id ([int]$Record.pid) -ErrorAction SilentlyContinue
    if (-not $process) { return $null }
    try {
        $startTicks = $process.StartTime.ToUniversalTime().Ticks
    }
    catch {
        return $null
    }
    if ([math]::Abs($startTicks - [int64]$Record.startTicks) -gt $identityToleranceTicks) { return $null }
    return $process
}

function Stop-ProcessTree {
    # Stops one tracked process and its descendants. taskkill /T is scoped to this PID's tree only.
    param([Parameter(Mandatory)][int]$ProcessId)
    & taskkill.exe /PID $ProcessId /T /F 2>&1 | Out-Null
}

function Read-LauncherState {
    if (-not (Test-Path -LiteralPath $stateFile -PathType Leaf)) { return $null }
    try {
        return Get-Content -LiteralPath $stateFile -Raw | ConvertFrom-Json
    }
    catch {
        throw "Detached sample state is unreadable: $stateFile. Remove it after confirming no owned sample processes remain."
    }
}

function Get-SampleProbeUrl {
    param([Parameter(Mandatory)][string]$Url)
    # Wildcard binds are not connectable addresses; probe loopback instead.
    return $Url -replace '^http://(0\.0\.0\.0|\[::\])', 'http://127.0.0.1'
}

function Wait-SampleReady {
    param([Parameter(Mandatory)][string]$Url, [Parameter(Mandatory)][System.Diagnostics.Process]$Process, [string]$Name)
    $deadline = (Get-Date).AddSeconds($readinessTimeoutSeconds)
    $probe = Get-SampleProbeUrl -Url $Url
    while ((Get-Date) -lt $deadline) {
        if ($Process.HasExited) {
            throw "$Name exited before becoming ready (exit $($Process.ExitCode))."
        }
        try {
            $response = Invoke-WebRequest -Uri $probe -UseBasicParsing -TimeoutSec 3
            if ($response.StatusCode -eq 200) { return }
        }
        catch {
            Start-Sleep -Milliseconds 500
        }
    }
    throw "$Name did not respond with HTTP 200 at $probe within $readinessTimeoutSeconds seconds."
}

function Start-SampleHost {
    param([Parameter(Mandatory)][object]$Sample, [Parameter(Mandatory)][string]$Url, [Parameter(Mandatory)][string]$LogPath)
    $project = Join-Path $RepositoryRoot $Sample.projectPath
    $errorPath = [IO.Path]::ChangeExtension($LogPath, '.err.log')
    $process = Start-Process -FilePath (Get-Command dotnet -CommandType Application).Source -ArgumentList @(
        'run', '--project', $project, '--no-launch-profile', '--no-build', '--configuration', 'Release',
        '--', '--urls', $Url) `
        -WorkingDirectory $RepositoryRoot -WindowStyle Hidden -PassThru `
        -RedirectStandardOutput $LogPath -RedirectStandardError $errorPath
    return $process
}

function Stop-StartedHosts {
    param([object[]]$Hosts)
    foreach ($hostRecord in $Hosts) {
        if ($hostRecord.Process -and -not $hostRecord.Process.HasExited) {
            Stop-ProcessTree -ProcessId $hostRecord.Process.Id
        }
    }
}

# ---------------------------------------------------------------------------------------------- validation

if ($Stop -and ($DryRun -or $Detach)) {
    throw '-Stop cannot be combined with -DryRun or -Detach.'
}

$registryErrors = @(Test-SampleRegistry -RegistryPath $registryPath -RepositoryRoot $RepositoryRoot)
if ($registryErrors.Count -gt 0) {
    $registryErrors | ForEach-Object { [Console]::Error.WriteLine("- $_") }
    throw 'Sample registry validation failed. Fix samples/SAMPLES.json before launching.'
}
$samples = @(Get-SampleRegistry -RegistryPath $registryPath)
Test-BindAddress -Address $BindHost

# ---------------------------------------------------------------------------------------------- stop

if ($Stop) {
    $state = Read-LauncherState
    if (-not $state) {
        Write-Host 'No detached sample state found. Nothing to stop.'
        exit 0
    }
    foreach ($record in @($state.entries)) {
        $process = Get-OwnedProcess -Record $record
        if ($process) {
            Stop-ProcessTree -ProcessId $process.Id
            Write-Launcher "Stopped $($record.name) (pid $($record.pid))." 'Yellow'
        }
        else {
            Write-Launcher "$($record.name) was not running (pid $($record.pid) no longer owned); nothing stopped." 'DarkYellow'
        }
    }
    Remove-Item -LiteralPath $stateFile -Force
    Write-Launcher 'Detached sample state cleared.' 'Green'
    exit 0
}

# ---------------------------------------------------------------------------------------------- plan

$urls = @{}
foreach ($sample in $samples) {
    $urls[$sample.id] = Get-SampleUrl -Port ([int]$sample.port) -BindHost $BindHost -Path $sample.path
}
$indexUrl = Get-SampleUrl -Port $indexPort -BindHost $BindHost -Path '/'

if ($DryRun) {
    Write-Host 'Dry run: registry validated. No restore, build, process start, stop or port check is performed.' -ForegroundColor Yellow
    foreach ($sample in $samples) {
        $project = $sample.projectPath
        Write-Host "[dry-run] dotnet restore $project"
        Write-Host "[dry-run] dotnet build $project --no-restore --configuration Release"
        Write-Host "[dry-run] dotnet run --project $project --no-launch-profile --no-build --configuration Release -- --urls $($urls[$sample.id])"
        Write-Host "  $($sample.name) => $($urls[$sample.id])"
    }
    Write-Host "Sample index URL: $indexUrl"
    exit 0
}

# ---------------------------------------------------------------------------------------------- existing state

$existing = Read-LauncherState
if ($existing) {
    $liveEntries = @($existing.entries | Where-Object { Get-OwnedProcess -Record $_ })
    if ($liveEntries.Count -eq $samples.Count -and $Detach) {
        Write-Launcher 'Detached sample set is already running. Nothing to do.' 'Green'
        Write-Launcher "Sample index URL: $indexUrl"
        exit 0
    }
    if ($liveEntries.Count -gt 0) {
        $names = ($liveEntries | ForEach-Object { "$($_.name) (pid $($_.pid))" }) -join ', '
        throw "Partial detached sample state in $stateDirectory. Still running: $names. Run eng/samples.ps1 -Stop to clean up owned processes, then retry."
    }
    Write-Launcher 'Clearing stale detached sample state (no owned processes are running).' 'DarkYellow'
    Remove-Item -LiteralPath $stateFile -Force
}

# ---------------------------------------------------------------------------------------------- preflight

Write-Launcher 'Sample ports:'
foreach ($sample in $samples) {
    Write-Launcher ("  {0}  {1} ({2})" -f $sample.port, $sample.name, $sample.path)
}

Write-Launcher "Checking port availability on $BindHost"
foreach ($sample in $samples) {
    if (-not (Test-PortAvailable -Address $BindHost -Port ([int]$sample.port))) {
        throw "Port conflict: $($sample.name) requires port $($sample.port) on $BindHost, which is already in use. No samples were started."
    }
}

New-Item -ItemType Directory -Path $logDirectory -Force | Out-Null

Write-Step 'Refreshing packaged browser bundle and building the solution'
& (Join-Path $PSScriptRoot 'build.ps1')

Write-Step 'Restoring and building every registered sample'
Build-SampleProjects -Samples $samples -RepositoryRoot $RepositoryRoot

# ---------------------------------------------------------------------------------------------- launch

$hostRecords = @()
try {
    Write-Launcher 'Launching samples:'
    foreach ($sample in $samples) {
        $url = $urls[$sample.id]
        $logPath = Join-Path $logDirectory "$($sample.id).out.log"
        $process = Start-SampleHost -Sample $sample -Url $url -LogPath $logPath
        $hostRecords += [pscustomobject]@{ Name = $sample.name; Id = $sample.id; Url = $url; Process = $process; LogPath = $logPath }
        Write-Launcher "- $($sample.name) => $url (pid $($process.Id), log $logPath)"
    }

    foreach ($hostRecord in $hostRecords) {
        Wait-SampleReady -Url $hostRecord.Url -Process $hostRecord.Process -Name $hostRecord.Name
        Write-Launcher "  ready: $($hostRecord.Name) $($hostRecord.Url)" 'Green'
    }
    $indexProbe = Invoke-WebRequest -Uri (Get-SampleProbeUrl -Url $indexUrl) -UseBasicParsing -TimeoutSec 5
    if ($indexProbe.StatusCode -ne 200) { throw "Sample index responded with HTTP $($indexProbe.StatusCode)." }
    $registryProbe = Invoke-WebRequest -Uri ((Get-SampleProbeUrl -Url $indexUrl).TrimEnd('/') + '/SAMPLES.json') -UseBasicParsing -TimeoutSec 5
    if ($registryProbe.StatusCode -ne 200) { throw "Sample index registry responded with HTTP $($registryProbe.StatusCode)." }
    Write-Launcher "Sample index URL: $indexUrl" 'Green'
}
catch {
    Stop-StartedHosts -Hosts $hostRecords
    throw
}

if ($Detach) {
    $state = [ordered]@{
        schemaVersion = 1
        bindHost      = $BindHost
        startedUtc    = (Get-Date).ToUniversalTime().ToString('o')
        entries       = @($hostRecords | ForEach-Object {
                [ordered]@{
                    id         = $_.Id
                    name       = $_.Name
                    url        = $_.Url
                    pid        = $_.Process.Id
                    startTicks = $_.Process.StartTime.ToUniversalTime().Ticks
                    log        = $_.LogPath
                }
            })
    }
    $state | ConvertTo-Json -Depth 5 | Set-Content -LiteralPath $stateFile -Encoding UTF8
    Write-Launcher "Detached sample processes are running. State: $stateFile" 'Green'
    exit 0
}

# Foreground: stay attached; any child exit or Ctrl+C stops only the processes this run started.
Write-Launcher 'All samples started. Press Ctrl+C to stop all sample processes.' 'Green'
try {
    while ($true) {
        Start-Sleep -Milliseconds 500
        foreach ($hostRecord in $hostRecords) {
            if ($hostRecord.Process.HasExited) {
                throw "$($hostRecord.Name) exited unexpectedly (exit $($hostRecord.Process.ExitCode)). See $($hostRecord.LogPath)"
            }
        }
    }
}
finally {
    Write-Launcher 'Stopping sample processes started by this run.' 'Yellow'
    Stop-StartedHosts -Hosts $hostRecords
}
