# 03-gpu-batch-join

Same reconciliation shape as `01-recon-matcher`, optimized with thread pool and Metal GPU compute on macOS.

## Commands (planned)

```bash
zig build run -Doptimize=ReleaseFast -- bench --mode single --a ../data/gateway.csv --b ../data/bank.csv
zig build run -Doptimize=ReleaseFast -- bench --mode threads --workers 8 ...
zig build run -Doptimize=ReleaseFast -- bench --mode gpu ...
```

## Implement next

See [PLAN.md](../PLAN.md) → Phase 3.

1. Reuse or share types from `01-recon-matcher`
2. `src/pool.zig` — CPU parallel baseline
3. `shaders/match.metal` + `src/gpu/metal.zig`
