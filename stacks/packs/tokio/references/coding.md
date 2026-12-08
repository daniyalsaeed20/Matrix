# Tokio — coding

On-demand pack reference (PKG-TK). Not always-on.

## Must

- Prefer structured concurrency patterns: task groups, join sets, or explicit handle tracking over anonymous `tokio::spawn` storms
- Propagate `CancellationToken` (or equivalent) through long-running work; check cancel at await points that matter
- Use `timeout` / `tokio::time` for waits that can hang on external systems
- Keep channels bounded unless an explicit unbounded design is documented
- Map errors at async boundaries; do not swallow cancel as success

## Prefer

- `tokio::select!` with cancel/timeout arms for multi-source waits
- Feature flags on the `tokio` crate that match what the code uses (do not enable unused full features by default without need)

## Avoid

- Nested `block_on` / recursive runtime entry from async contexts
- Holding locks across `.await` without a clear Sync story
