# SQLite — performance

On-demand pack reference (PKG-SQL). Not always-on.

## Must

- Measure hot queries under realistic row counts before claiming performance done
- Evaluate WAL vs DELETE journal for the workload; document the choice
- Bound concurrent writers; avoid defaulting to contended multi-writer without evidence
- Index for real query patterns; do not add speculative indexes that slow writes without need

## Edge

- Benches optional; never claim perf done from unrun benches
- `m4trix-performance` remains parked (BL-007); route perf risks to verifier + these refs + research when needed
- Large migrations may need batched apply + progress evidence
