#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PROJECT="${1:-}"

if [[ -z "$PROJECT" ]]; then
  echo "Usage: $0 <01-recon-matcher|02-market-engine|03-gpu-batch-join> [-- zig-run-args...]"
  exit 1
fi

shift || true
DIR="$ROOT/$PROJECT"
[[ -d "$DIR" ]] || { echo "Unknown project: $PROJECT"; exit 1; }

cd "$DIR"
exec zig build run -Doptimize=ReleaseFast -- "$@"
