# Pushes, builds and deploys a release of the web app. Run it from the
# repository root, in Windows PowerShell 5.1 or later:
#
#     .\tool\release.ps1
#
# It stops at the first error. Running it again after fixing the cause is safe.
# The chat Worker is deployed on its own: see worker/README.md.

$ErrorActionPreference = 'Stop'

$project = 'solar-system-3d-viz'
$site = "https://$project.web.app/"
$firebase = "$env:APPDATA\npm\firebase.cmd"
$tag = 'v2.0.0'

# PowerShell 5.1 carries on when a program fails, so every program runs through
# this, which stops on a non-zero exit code.
function Invoke-Step([string]$name, [scriptblock]$command) {
    Write-Host "`n== $name" -ForegroundColor Cyan
    $global:LASTEXITCODE = 0
    & $command
    if ($LASTEXITCODE -ne 0) { throw "$name failed (exit code $LASTEXITCODE)." }
}

# The paths below are relative to the repository root.
if (-not ((Test-Path 'pubspec.yaml') -and (Test-Path 'firebase.json'))) {
    throw 'Run this from the repository root.'
}

# Everything needed later is here, so nothing is pushed if it can't be deployed.
if (-not (Test-Path $firebase)) { throw "The Firebase CLI isn't at $firebase." }

# A release comes from main.
$branch = Invoke-Step 'Check the branch' { git branch --show-current }
if ($branch -ne 'main') { throw "On '$branch', not on main." }

# What is built must be what is committed.
$changes = Invoke-Step 'Check the working tree' { git status --porcelain }
if ($changes) { throw "The working tree isn't clean:`n$($changes -join "`n")" }

# The tag must exist, and be part of main, before anything is pushed.
Invoke-Step "Check the tag $tag" { git merge-base --is-ancestor "refs/tags/$tag" main }

# Build first: nothing is pushed if this fails. It refuses a build with an API
# key in it.
Invoke-Step 'Build the web app' { dart run tool/build_web.dart }

# Push main first, so the tag points at a commit GitHub already shows on it.
Invoke-Step 'Push main' { git push origin main }
Invoke-Step "Push $tag" { git push origin "refs/tags/$tag" }

Invoke-Step 'Deploy' { & $firebase deploy --only hosting --project $project }

# Show how browsers may cache the live page and the app itself.
foreach ($url in $site, "${site}main.dart.js") {
    $headers = Invoke-Step "Read the headers of $url" { curl.exe -sS -I $url }
    $status = $headers | Select-Object -First 1
    if ($status -notmatch ' 200') { throw "$url answered: $status" }
    $cache = [string]($headers | Where-Object { $_ -match '^cache-control:' })
    Write-Host $cache
    if ($cache -notmatch 'no-cache') { throw "Deployed, but no-cache is NOT in the Cache-Control header of $url." }
}
Write-Host "`nDeployed. no-cache is there: the next visit gets this version." -ForegroundColor Green
