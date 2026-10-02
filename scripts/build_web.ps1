# Release web build with the NASA APOD key passed in via --dart-define.
# PowerShell twin of build_web.sh - keep the two in sync.
#
# Usage:
#   $env:NASA_API_KEY = "your_key"; .\scripts\build_web.ps1 [extra flutter build args]
#
# The key is read from the environment, never stored in the repo. Refuses to
# build without it, since the app would otherwise silently fall back to
# NASA's DEMO_KEY (30 requests/hour per IP).
$ErrorActionPreference = 'Stop'

Set-Location (Join-Path $PSScriptRoot '..')

$key = "$env:NASA_API_KEY".Trim()

if (-not $key) {
    Write-Host 'ERROR: NASA_API_KEY environment variable is not set.' -ForegroundColor Red
    Write-Host '  Get a free key at https://api.nasa.gov, then run:' -ForegroundColor Red
    Write-Host '    $env:NASA_API_KEY = "your_key"; .\scripts\build_web.ps1' -ForegroundColor Red
    exit 1
}

if ($key -eq 'DEMO_KEY') {
    Write-Host 'ERROR: NASA_API_KEY is DEMO_KEY - use your personal key from https://api.nasa.gov.' -ForegroundColor Red
    exit 1
}

Write-Host "Building web release with NASA_API_KEY ($($key.Length) chars)..."
flutter build web --release "--dart-define=NASA_API_KEY=$key" @args
exit $LASTEXITCODE
