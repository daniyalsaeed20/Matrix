# Tokio — testing

On-demand pack reference (PKG-TK). Not always-on.

## Must

- When a feature **claims** cancellation or graceful shutdown, tests must cover those paths (happy cancel, shutdown drain/abort, and a fail/timeout edge proportionate to risk)
- Cover backpressure or bound-hit behaviour when bounded channels/semaphores are load-bearing
- Prefer deterministic async tests (`tokio::test` / time pause where appropriate) over flaky sleeps alone

## Edge

- Integration tests under `tests/` when task supervision crosses crate boundaries
- Mixed sync/async edges: document and, when critical, test the bridging path
- See `cancelShutdown.md` for the REVIEW evidence hook when cancel/shutdown is claimed
