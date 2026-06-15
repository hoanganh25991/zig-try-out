# zig-settlement-lab

Hands-on Zig experiments for **payment reconciliation**, **market-data aggregation**, and **GPU batch matching** — aimed at developers coming from Spring/Java and database/index work.

> **Repo name:** use **`zig-settlement-lab`**.  
> This folder is currently `zig-try-out`; rename when you like:
> `mv zig-try-out zig-settlement-lab`

## Projects

| Dir | What it teaches | Your Java world |
|-----|-----------------|-----------------|
| [`01-recon-matcher`](01-recon-matcher/) | Ledger A vs B, hash index, mismatch report | reconciliation batch, settlement |
| [`02-market-engine`](02-market-engine/) | Tick replay → OHLCV candles, SMA/VWAP | time-series, analytics |
| [`03-gpu-batch-join`](03-gpu-batch-join/) | Parallel + Metal GPU key lookup | large join / anti-join at scale |

Full roadmap: **[PLAN.md](PLAN.md)**

## Quick start

```bash
chmod +x setup.sh scripts/*.sh
./setup.sh
```

Run a project:

```bash
./scripts/run.sh 01-recon-matcher
./scripts/run.sh 02-market-engine
./scripts/run.sh 03-gpu-batch-join
```

Benchmark (after you implement `bench` subcommands):

```bash
./scripts/bench.sh 01-recon-matcher
```

Manual build from a subdirectory:

```bash
cd 01-recon-matcher
zig build run -Doptimize=ReleaseFast
zig build test
```

## Requirements

- macOS (Metal path in project 03 targets Apple Silicon / macOS)
- [Homebrew](https://brew.sh) (setup script uses it to install Zig)
- Zig **0.16+** (`zig version`)

## Layout

```
zig-settlement-lab/
├── setup.sh                 # install Zig + build all projects
├── scripts/
│   ├── run.sh               # run one project
│   └── bench.sh             # ReleaseFast benchmark runner
├── PLAN.md                  # implementation plan (all 3 projects)
├── 01-recon-matcher/
├── 02-market-engine/
└── 03-gpu-batch-join/
```

## Why this repo name?

**`zig-settlement-lab`** — settlement covers reconciliation and payment-adjacent matching; *lab* signals experiments, not production gateway code. Alternatives: `zig-ledger-engine`, `zig-recon-forge`.

## Status

Scaffold only. Each project prints a stub message and passes `zig build test`. Follow [PLAN.md](PLAN.md) phase by phase.
