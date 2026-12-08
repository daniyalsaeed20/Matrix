# TypeScript — testing

On-demand pack reference (PKG-TS). Not always-on.

## Must

- Unit-test critical pure logic and boundary validators (happy / fail / edge) proportionate to risk
- Typecheck (`tsc --noEmit` or CI equivalent) must pass for changed scope before done
- Prefer tests that fail on invalid external payloads, not only on happy typed fixtures

## Edge

- Snapshot/UI tests belong to framework packs (svelte, etc.) when UI is significant
- Do not claim “types are the tests” for untrusted I/O
