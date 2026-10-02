#!/usr/bin/env bash
# Release web build with the NASA APOD key passed in via --dart-define.
#
# Usage:
#   NASA_API_KEY=your_key ./scripts/build_web.sh [extra flutter build args]
#
# The key is read from the environment, never stored in the repo. Refuses to
# build without it, since the app would otherwise silently fall back to
# NASA's DEMO_KEY (30 requests/hour per IP).
set -euo pipefail

cd "$(dirname "$0")/.."

key="${NASA_API_KEY:-}"
key="${key//[[:space:]]/}"

if [[ -z "$key" ]]; then
  echo "ERROR: NASA_API_KEY environment variable is not set." >&2
  echo "  Get a free key at https://api.nasa.gov, then run:" >&2
  echo "    NASA_API_KEY=your_key ./scripts/build_web.sh" >&2
  exit 1
fi

if [[ "$key" == "DEMO_KEY" ]]; then
  echo "ERROR: NASA_API_KEY is DEMO_KEY — use your personal key from https://api.nasa.gov." >&2
  exit 1
fi

echo "Building web release with NASA_API_KEY (${#key} chars)..."
flutter build web --release --dart-define=NASA_API_KEY="$key" "$@"
