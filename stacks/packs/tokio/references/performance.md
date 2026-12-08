# Tokio — performance

On-demand pack reference (PKG-TK). Not always-on.

## Must

- Bound concurrency and queue depth; measure under load before claiming throughput done
- Keep blocking work off the async worker threads (`spawn_blocking` with a bound)
- Prefer backpressure over unbounded buffering when producers outpace consumers

## Edge

- Benches optional; never claim perf done from unrun benches
- `m4trix-performance` remains parked (BL-007); route perf risks to verifier + these refs + research when needed
