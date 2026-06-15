# Implementation plan — zig-settlement-lab

Three projects, ordered by difficulty. Each builds on skills from the previous one.

```
01-recon-matcher  →  02-market-engine  →  03-gpu-batch-join
   CPU + indexes       time-series            parallel / GPU
```

---

## Phase 0 — Repo bootstrap (done)

- [x] `setup.sh` installs Zig and builds all projects
- [x] Subdirectories with `zig init` scaffolds
- [x] `scripts/run.sh` and `scripts/bench.sh`

---

## Phase 1 — `01-recon-matcher`

**Goal:** Match two payment ledgers and report mismatches fast.

### Milestone 1.1 — Data model

| Task | File | Notes |
|------|------|-------|
| Define `Txn` struct | `src/txn.zig` | `id: []const u8`, `amount_cents: i64`, `currency: [3]u8`, `ts: i64` |
| CSV parser | `src/csv.zig` | No full CSV lib; split lines, handle quoted fields |
| Synthetic generator | `src/generate.zig` | `generate --rows 5_000_000 --out data/gateway.csv` |

### Milestone 1.2 — Index + match

| Task | File | Notes |
|------|------|-------|
| Hash map index | `src/index.zig` | `StringHashMap(Txn)` or custom open-addressing |
| Reconciliation pass | `src/match.zig` | missing in B, missing in A, amount mismatch |
| Report writer | `src/report.zig` | summary counts + first N mismatch samples |

### Milestone 1.3 — Benchmark

| Task | File | Notes |
|------|------|-------|
| Timer harness | `src/bench.zig` | `std.time.Timer`, ns/row |
| CLI | `src/main.zig` | subcommands: `generate`, `match`, `bench` |
| Compare with Java | `docs/java-compare.md` | optional JMH sketch for same CSV |

### Success criteria

- 5M × 5M row match completes in **&lt; 30s** on a laptop (ReleaseFast)
- Peak RSS stable (arena allocator per file load)
- Output: `matched`, `missing_a`, `missing_b`, `amount_mismatch`

---

## Phase 2 — `02-market-engine`

**Goal:** Replay tick CSV → OHLCV candles + simple indicators (TradingView backend slice).

### Milestone 2.1 — Tick ingest

| Task | File | Notes |
|------|------|-------|
| `Tick` struct | `src/tick.zig` | `symbol`, `price`, `qty`, `ts_ms` |
| Ring buffer | `src/buffer.zig` | fixed-capacity for live window |
| CSV / replay reader | `src/replay.zig` | read ticks in timestamp order |

### Milestone 2.2 — Candle aggregation

| Task | File | Notes |
|------|------|-------|
| Bucketed candles | `src/candle.zig` | 1s / 1m / 5m intervals |
| OHLCV state machine | `src/aggregator.zig` | update on each tick |
| Symbol index | `src/symbols.zig` | `HashMap(symbol → CandleBuilder)` |

### Milestone 2.3 — Indicators + output

| Task | File | Notes |
|------|------|-------|
| SMA / VWAP | `src/indicators.zig` | rolling window |
| JSON export | `src/export.zig` | candles for chart tools |
| CLI | `src/main.zig` | `replay`, `aggregate`, `bench` |

### Milestone 2.4 — Optional visualization

| Task | Notes |
|------|-------|
| Terminal sparkline | unicode blocks in stdout |
| raylib chart | later; not required for core learning |

### Success criteria

- Replay **10M ticks** in **&lt; 10s**
- Correct OHLCV for known test fixture (unit tests in `src/candle.zig`)
- Export JSON loadable in any chart UI

---

## Phase 3 — `03-gpu-batch-join`

**Goal:** Same logical problem as recon (#1), but parallel CPU then GPU (Metal on macOS).

### Milestone 3.1 — CPU parallel baseline

| Task | File | Notes |
|------|------|-------|
| Partition input | `src/partition.zig` | shard keys by hash |
| Worker pool | `src/pool.zig` | `std.Thread` per shard |
| Merge results | `src/merge.zig` | combine mismatch sets |

### Milestone 3.2 — GPU-ready data layout

| Task | File | Notes |
|------|------|-------|
| SOA key array | `src/keys.zig` | `[]u64` hashed ids, contiguous |
| Bitmap / flag array | `src/flags.zig` | match result per key |
| Upload buffers | `src/gpu/buffer.zig` | Metal buffer wrappers |

### Milestone 3.3 — Metal compute (macOS)

| Task | File | Notes |
|------|------|-------|
| Shader | `shaders/match.metal` | kernel: `keys_a[i]` in set B |
| Metal bridge | `src/gpu/metal.zig` | `@cImport` Metal headers |
| Fallback | `src/gpu/stub.zig` | compile when not on macOS |

### Milestone 3.4 — Benchmark compare

| Task | Notes |
|------|-------|
| `bench` subcommand | single-thread vs thread pool vs GPU |
| Report table | ns/key, speedup column |

### Success criteria

- CPU parallel ≥ **3×** speedup on 8 cores vs single-thread
- GPU path runs on Apple Silicon (even if speedup is modest at first)
- Same mismatch count as `01-recon-matcher` on shared fixture

---

## Cross-cutting conventions

| Topic | Convention |
|-------|------------|
| Allocator | `arena` per file/batch; `gpa` only at top level |
| Errors | `!void` with `error` sets; no panic in library code |
| CLI | `std.process.Init` + subcommand enum |
| Benchmarks | always `-Doptimize=ReleaseFast`; warm-up iteration |
| Tests | `zig build test` per project |
| Data | `data/` gitignored except `data/fixtures/*.csv` (small) |

---

## Suggested timeline

| Week | Focus |
|------|-------|
| 1 | Phase 1 milestones 1.1–1.2 |
| 2 | Phase 1 milestone 1.3 + Java comparison |
| 3 | Phase 2 milestones 2.1–2.2 |
| 4 | Phase 2 milestone 2.3 |
| 5–6 | Phase 3 (CPU parallel first, Metal when ready) |

---

## Skills map (Java → Zig)

| You already know | Shows up here |
|------------------|---------------|
| JDBC batch insert | arena + contiguous `Txn` arrays |
| DB index seek | hash map in `01` and `03` |
| Spring Batch job | `match` pass = one deterministic pipeline |
| Reconciliation report | `report.zig` mismatch summary |
| Time-series DB | `02` candle buckets |
| Kafka consumer lag | `02` replay reader backpressure |
