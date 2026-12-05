# Sample registry helpers shared by tooling/scripts/validate-samples-registry.ps1, eng/samples.ps1 and
# eng/release-check.ps1. The registry samples/SAMPLES.json is authoritative.
Set-StrictMode -Version Latest

$RegistryRelativePath = 'samples/SAMPLES.json'
$RequiredFields = @('id', 'name', 'description', 'projectPath', 'port', 'path')
$ReservedPortMinimum = 5100
$ReservedPortMaximum = 5199
$IndexSampleId = 'sample-index'
$IndexPort = 5100

function Get-SampleRegistry {
    # Returns the sample entries from a registry file. Throws when the file is missing or not parseable.
    param(
        [Parameter(Mandatory)][string]$RegistryPath
    )
    if (-not (Test-Path -LiteralPath $RegistryPath -PathType Leaf)) {
        throw "Sample registry not found: $RegistryPath"
    }
    try {
        $document = Get-Content -LiteralPath $RegistryPath -Raw | ConvertFrom-Json
    }
    catch {
        throw "Failed to parse sample registry: $RegistryPath ($($_.Exception.Message))"
    }
    if ($null -eq $document.samples -or @($document.samples).Count -eq 0) {
        throw "samples/SAMPLES.json must contain a non-empty 'samples' array."
    }
    return @($document.samples)
}

function Test-SampleRegistry {
    # Returns a list of validation errors. An empty list means the registry is valid.
    param(
        [Parameter(Mandatory)][string]$RegistryPath,
        [Parameter(Mandatory)][string]$RepositoryRoot
    )
    $errors = New-Object System.Collections.Generic.List[string]

    if (-not (Test-Path -LiteralPath $RegistryPath -PathType Leaf)) {
        $errors.Add("Sample registry not found: $RegistryPath")
        return $errors.ToArray()
    }

    try {
        $document = Get-Content -LiteralPath $RegistryPath -Raw | ConvertFrom-Json
    }
    catch {
        $errors.Add("Failed to parse sample registry: $RegistryPath")
        return $errors.ToArray()
    }

    $samples = @($document.samples)
    if ($samples.Count -eq 0) {
        $errors.Add("samples/SAMPLES.json must contain a non-empty 'samples' array.")
        return $errors.ToArray()
    }

    $seenIds = @{}
    $seenPorts = @{}
    for ($i = 0; $i -lt $samples.Count; $i++) {
        $entry = $samples[$i]
        $index = $i + 1
        $properties = @($entry.PSObject.Properties.Name)
        $missingFields = @($RequiredFields | Where-Object { $properties -notcontains $_ })
        if ($missingFields.Count -gt 0) {
            $errors.Add("Entry $index is missing required fields: $($missingFields -join ', ')")
            continue
        }

        $id = [string]$entry.id
        if ([string]::IsNullOrWhiteSpace($id)) {
            $errors.Add("Entry $index has invalid id: '$id'")
        }
        elseif ($seenIds.ContainsKey($id)) {
            $errors.Add("Duplicate sample id '$id' (entries $($seenIds[$id]) and $index).")
        }
        else {
            $seenIds[$id] = $index
        }

        $projectPath = [string]$entry.projectPath
        if ([string]::IsNullOrWhiteSpace($projectPath)) {
            $errors.Add("Entry $index has invalid projectPath: '$projectPath'")
        }
        elseif (-not (Test-Path -LiteralPath (Join-Path $RepositoryRoot $projectPath) -PathType Leaf)) {
            $errors.Add("Entry $index projectPath does not exist: $projectPath")
        }

        $port = $entry.port
        if ($port -isnot [int] -and $port -isnot [long]) {
            $errors.Add("Entry $index port must be an integer: '$port'")
        }
        elseif ($port -lt $ReservedPortMinimum -or $port -gt $ReservedPortMaximum) {
            $errors.Add("Entry $index port $port is outside reserved range $ReservedPortMinimum-$ReservedPortMaximum.")
        }
        elseif ($seenPorts.ContainsKey([string]$port)) {
            $errors.Add("Duplicate port ${port}: '$($seenPorts[[string]$port])' and '$id'.")
        }
        else {
            $seenPorts[[string]$port] = $id
        }

        $path = [string]$entry.path
        if ([string]::IsNullOrWhiteSpace($path)) {
            $errors.Add("Entry $index has invalid path value: '$path'")
        }
        elseif (-not $path.StartsWith('/')) {
            $errors.Add("Entry $index path must start with '/': $path")
        }
    }

    # Every sample project under samples/<name>/<name>.csproj must be registered, and nothing else.
    $samplesRoot = Join-Path $RepositoryRoot 'samples'
    $filesystemProjects = @(Get-ChildItem -LiteralPath $samplesRoot -Filter '*.csproj' -Recurse -Depth 1 -File |
        ForEach-Object { [IO.Path]::GetRelativePath($RepositoryRoot, $_.FullName) -replace '\\', '/' } | Sort-Object)
    $registeredProjects = @($samples | ForEach-Object { [string]$_.projectPath } | Sort-Object)
    $missingProjects = @($filesystemProjects | Where-Object { $registeredProjects -notcontains $_ })
    $extraProjects = @($registeredProjects | Where-Object { $filesystemProjects -notcontains $_ })
    if ($missingProjects.Count -gt 0) {
        $errors.Add("Sample projects missing from registry: $($missingProjects -join ', ')")
    }
    if ($extraProjects.Count -gt 0) {
        $errors.Add("Registry entries pointing to missing projects: $($extraProjects -join ', ')")
    }

    $indexEntries = @($samples | Where-Object { $_.id -eq $IndexSampleId })
    if ($indexEntries.Count -eq 0) {
        $errors.Add("Registry must include id='$IndexSampleId'.")
    }
    elseif ([int]$indexEntries[0].port -ne $IndexPort) {
        $errors.Add("SampleIndex must be assigned to port $IndexPort.")
    }

    # Launch profile ports must agree with the registry so the index and the launched hosts match.
    foreach ($entry in $samples) {
        $projectPath = [string]$entry.projectPath
        $launchSettings = Join-Path $RepositoryRoot ([IO.Path]::GetDirectoryName($projectPath)) 'Properties/launchSettings.json'
        if (-not (Test-Path -LiteralPath $launchSettings -PathType Leaf)) { continue }
        $profiles = (Get-Content -LiteralPath $launchSettings -Raw | ConvertFrom-Json).profiles
        $urls = @($profiles.PSObject.Properties.Value | ForEach-Object { [string]$_.applicationUrl })
        $expected = "http://127.0.0.1:$($entry.port)"
        if (-not ($urls | Where-Object { $_ -eq $expected })) {
            $errors.Add("launchSettings for $($entry.id) must bind $expected (found: $($urls -join ', ')): $projectPath")
        }
    }

    return $errors.ToArray()
}

function Get-SampleUrl {
    param(
        [Parameter(Mandatory)][int]$Port,
        [Parameter(Mandatory)][string]$BindHost,
        [string]$Path = '/'
    )
    return "http://${BindHost}:${Port}${Path}"
}

function Build-SampleProjects {
    # Real restore and Release build of every registered sample project (samples are outside the solution).
    param(
        [Parameter(Mandatory)][object[]]$Samples,
        [Parameter(Mandatory)][string]$RepositoryRoot
    )
    foreach ($entry in $Samples) {
        $project = Join-Path $RepositoryRoot $entry.projectPath
        Write-Host "==> Restoring and building $($entry.name) ($($entry.projectPath))" -ForegroundColor Cyan
        & dotnet restore $project
        if ($LASTEXITCODE -ne 0) { throw "Restore failed for $($entry.id) (exit $LASTEXITCODE)." }
        & dotnet build $project --no-restore --configuration Release
        if ($LASTEXITCODE -ne 0) { throw "Build failed for $($entry.id) (exit $LASTEXITCODE)." }
    }
}

Export-ModuleMember -Function Get-SampleRegistry, Test-SampleRegistry, Get-SampleUrl, Build-SampleProjects -Variable RegistryRelativePath
