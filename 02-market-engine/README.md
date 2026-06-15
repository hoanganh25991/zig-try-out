# 02-market-engine

Replay tick data and build OHLCV candles with simple indicators (SMA, VWAP).

## Commands (planned)

```bash
zig build run -Doptimize=ReleaseFast -- generate --ticks 5000000 --out ../data/ticks.csv
zig build run -Doptimize=ReleaseFast -- replay --in ../data/ticks.csv --interval 1m
zig build run -Doptimize=ReleaseFast -- bench --in ../data/ticks.csv
```

## Implement next

See [PLAN.md](../PLAN.md) → Phase 2.

1. `src/tick.zig` — tick struct
2. `src/candle.zig` — OHLCV buckets
3. `src/aggregator.zig` — per-symbol state
