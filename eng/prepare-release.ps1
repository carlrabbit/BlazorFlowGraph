# Validates that a release tag can be prepared from the current commit. Read-only with respect to tags and remotes
# except for fetching origin/main. Requires vX.X.X.X syntax, a clean committed checkout and a HEAD reachable from
# origin/main. An existing local tag must resolve to HEAD. Nothing is pushed, tagged or published.
[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$Tag
)

. (Join-Path $PSScriptRoot 'common.ps1')
Set-Location -LiteralPath $RepositoryRoot

Require-Command git

if ($Tag -notmatch '^v\d+\.\d+\.\d+\.\d+$') {
    throw "Release tag '$Tag' is invalid. Expected format: vX.X.X.X"
}
$normalizedVersion = $Tag.Substring(1)

Write-Step 'Checking for a clean committed checkout'
$status = @(git status --porcelain)
if ($status.Count -gt 0) {
    throw "Release preparation requires a clean committed checkout ($($status.Count) uncommitted change(s))."
}

$head = (git rev-parse HEAD).Trim()
if ($LASTEXITCODE -ne 0) { throw 'Could not resolve HEAD.' }

Write-Step 'Fetching origin/main (read-only)'
git fetch --no-tags origin main 2>&1 | Out-Null
if ($LASTEXITCODE -ne 0) {
    throw 'Failed to fetch origin/main, which is required to verify that the release commit comes from main.'
}

git merge-base --is-ancestor $head 'refs/remotes/origin/main'
if ($LASTEXITCODE -ne 0) {
    throw "Release commit $head is not reachable from origin/main. Prepare releases only from commits on main."
}

$existingTag = (git rev-parse -q --verify "refs/tags/$Tag" 2>$null)
if ($LASTEXITCODE -eq 0 -and $existingTag) {
    $tagCommit = (git rev-parse "$Tag^{commit}").Trim()
    if ($tagCommit -ne $head) {
        throw "Local tag $Tag resolves to $tagCommit, not HEAD $head. Tags are not moved by this command."
    }
    Write-Host "Local tag $Tag already points at HEAD." -ForegroundColor DarkGray
}

Write-Host "Prepared release $Tag (version $normalizedVersion) from commit $head." -ForegroundColor Green
