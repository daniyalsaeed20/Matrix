# V3 Verify — Agents, routing, context, Guard (Phases C–D)

## Agents

| Location | Count | Notes |
|----------|------:|-------|
| `agents/` | 20 | Canonical |
| `.cursor/agents/` | 20 | Dogfood synced |
| `~/.cursor/agents/` | 14 | **Stale** — missing rust/sqlite/svelte/swift/tauri/typescript |

| Sev | Finding |
|-----|---------|
| MAJOR | Machine globals lack 6 v3 specialists until captain Fresh / reinstall globals (activation is T20) |
| MINOR | `m4trix-product` / `m4trix-requirements` absent from routing `agentPaths` presence checks |
| OK | Shared specialists by design (tokio→rust, fts5→sqlite, macos/ffi→swift, design→design-system) |
| OK | No per-stack pipeline forks in product/module/patch skills |

## Routing & pipelines

- `docs/sdlc/routing-policy.json` ≡ `templates/sdlc/routing-policy.json` (hash match).
- Stack rows present for v3 packs; `Evaluate-Routing.ps1` is policy-driven (no hardcoded stack forks).
- Pipelines retain shared product/module/patch/recovery; pack expansion via routing only.

## Context budget

| Metric | Value |
|--------|-------|
| Core 00–05 always-on | **12480** bytes |
| Ceiling (CTX-001) | **13804** |
| Within budget | **Yes** (headroom 1324) |
| Stack rules | Separate; not in always-on numerator |

Do **not** claim token/cost reduction without measurements (CTX-003 remains limited).

## Guard (23 validators)

Pre-T17 (8): task-state, regression, recovery, routing, research, visual, completion, approval.  
T17 adapters (15): stack-registry, stack-composition, technology-approval, dependency-licence, arch-boundary, ipc-interop-contract, tauri-capability, csp-policy, unsafe-rust, db-migration, concurrency-risk, native-permission, performance-evidence, platform-verify, rule-scope.

Severity classes used: **BLOCK** / **REVIEW** / **ADVISORY** (see validators README + GUARD_BYPASS_MATRIX.md).

### Fixture suite (this run)

Command: `bootstrap/guard/tests/Invoke-GuardTests.ps1`  
Result: **PASSED** (`RESULT: all Guard tests passed`, exit 0) — log `docs/sdlc/v3_verify/guard-tests.out.txt`.

Honest limits (from bypass matrix):

- Guard is **not** an OS sandbox; does not prove FFI memory safety or semantic correctness.
- Preventive deny hooks largely unverified/unregistered; completion gate is the real enforcement point.
- Adapters are signal-field / fixture oriented — residual false-negative risk if agents omit signals.

| Sev | Finding |
|-----|---------|
| OK | ± fixtures exist for T17 adapters; suite green |
| MEDIUM | Preventive hooks residual → process reliance |
| ADVISORY | Do not claim Guard guarantees security/memory safety |
