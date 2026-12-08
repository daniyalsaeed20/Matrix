# Svelte — testing

On-demand pack reference (PKG-SV). Not always-on.

## Must

- Component-test critical interactive flows (happy / fail / edge) proportionate to risk
- Prefer tests that catch broken props/events and empty/error UI states
- When TypeScript is enabled, typecheck changed scope before done

## Significant UI

- Visual verification requires real render evidence and honest `ACTIVE_TASK.verificationEvidence.visualStatus`
- Widget/static analysis alone ≠ `visually_verified`

## Edge

- Snapshot tests are optional aids — not a substitute for interaction or a11y checks on critical controls
