# TypeScript — coding

On-demand pack reference (PKG-TS). Not always-on.

## Greenfield

- `strict: true` (TS 6+ defaults align — do not weaken without DECISIONS)
- Prefer `noUncheckedIndexedAccess` / exact optional property checks when starting new apps if the team can absorb them
- Export explicit types for public surfaces; avoid leaking implementation types across packages

## Everyday

- Prefer `unknown` + type guards / schema parse at edges over `any`
- Discriminated unions for state machines and result types
- `async` functions return meaningful types; callers handle rejection
- Do not use non-null assertions (`!`) to silence compiler errors without a local invariant comment

## Existing codebases

Tighten types in files you touch. Broad `any` removal outside scope stays backlog unless the captain expands the task.
