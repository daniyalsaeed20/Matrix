# SQLite FTS5 — performance

On-demand pack reference (PKG-FTS). Not always-on.

## Must

- Measure search latency and ranking quality under a **realistic corpus size** before claiming search done
- Cover empty-index and post-rebuild cold paths as edges
- Avoid unbounded prefix/wildcard patterns that force full scans on large corpora without evidence
- Document rebuild cost for bulk reindex jobs

## Edge

- Benches optional; never claim perf done from unrun benches
- `m4trix-performance` remains parked (BL-007); route perf risks to verifier + these refs when needed
- Tokenizer/stemmer choices affect both quality and index size — record the tradeoff
