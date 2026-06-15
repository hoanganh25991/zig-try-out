# 01-recon-matcher

Match two payment ledgers (gateway export vs bank file) and report mismatches.

## Commands (planned)

```bash
zig build run -Doptimize=ReleaseFast -- generate --rows 1000000 --out ../data/gateway.csv
zig build run -Doptimize=ReleaseFast -- match --a ../data/gateway.csv --b ../data/bank.csv
zig build run -Doptimize=ReleaseFast -- bench --a ../data/gateway.csv --b ../data/bank.csv
```

## Implement next

See [PLAN.md](../PLAN.md) → Phase 1.

1. `src/txn.zig` — row struct
2. `src/csv.zig` — parser
3. `src/match.zig` — hash index + compare
