#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PROJECT="${1:-01-recon-matcher}"

DIR="$ROOT/$PROJECT"
[[ -d "$DIR" ]] || { echo "Unknown project: $PROJECT"; exit 1; }

echo "==> ReleaseFast build: $PROJECT"
(cd "$DIR" && zig build -Doptimize=ReleaseFast)

echo "==> Running benchmark (pass extra args after project name)"
shift || true
(cd "$DIR" && zig build run -Doptimize=ReleaseFast -- bench "$@")
