#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
MIN_ZIG="0.16.0"

info()  { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
warn()  { printf '\033[1;33m!!>\033[0m %s\n' "$*"; }
error() { printf '\033[1;31mERR>\033[0m %s\n' "$*" >&2; exit 1; }

version_ge() {
  # usage: version_ge "0.16.0" "0.15.0" -> true
  local IFS=.
  local i ver_a=($1) ver_b=($2)
  for ((i = 0; i < 3; i++)); do
    local a=${ver_a[i]:-0} b=${ver_b[i]:-0}
    if ((10#$a > 10#$b)); then return 0; fi
    if ((10#$a < 10#$b)); then return 1; fi
  done
  return 0
}

install_zig() {
  if ! command -v brew >/dev/null 2>&1; then
    error "Homebrew not found. Install Zig manually: https://ziglang.org/download/"
  fi
  info "Installing Zig via Homebrew..."
  brew install zig
}

ensure_zig() {
  if command -v zig >/dev/null 2>&1; then
    local current
    current="$(zig version)"
    if version_ge "$current" "$MIN_ZIG"; then
      info "Zig $current (ok)"
      return
    fi
    warn "Zig $current is older than $MIN_ZIG; upgrading..."
    brew upgrade zig || brew install zig
  else
    install_zig
  fi
  command -v zig >/dev/null 2>&1 || error "Zig install failed"
  info "Zig $(zig version)"
}

build_project() {
  local dir="$1"
  local name
  name="$(basename "$dir")"
  info "Building $name (ReleaseFast)..."
  (cd "$dir" && zig build -Doptimize=ReleaseFast)
}

run_smoke() {
  local dir="$1"
  local name
  name="$(basename "$dir")"
  info "Smoke run $name..."
  (cd "$dir" && zig build run -Doptimize=ReleaseFast)
}

main() {
  info "zig-settlement-lab setup"
  info "Root: $ROOT"

  ensure_zig

  local projects=(
    "$ROOT/01-recon-matcher"
    "$ROOT/02-market-engine"
    "$ROOT/03-gpu-batch-join"
  )

  for dir in "${projects[@]}"; do
    [[ -d "$dir" ]] || error "Missing project dir: $dir"
    build_project "$dir"
  done

  info "Setup complete."
  echo
  echo "Next steps:"
  echo "  ./scripts/run.sh 01-recon-matcher"
  echo "  ./scripts/run.sh 02-market-engine -- --help"
  echo "  ./scripts/bench.sh 01-recon-matcher"
  echo
  echo "Read PLAN.md for the full implementation roadmap."
}

main "$@"
