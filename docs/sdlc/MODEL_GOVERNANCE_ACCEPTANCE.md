# Acceptance report — Matrix Model Governance and Cost Protection

| Field | Value |
|-------|-------|
| Date | 2026-12-10 |
| Authority | Captain DECISION — Model Governance and Cost Protection |
| Scale | module (kit governance; not product-app behavior) |
| EGM | Complete — [EGM_REVIEW.md](EGM_REVIEW.md); Blocking open = false |
| Always-on core | 12571 ≤ 13804 (CTX-001) |

## Root cause

Unsafe `model: inherit` plus omitted Task `model` made Matrix-controlled subagents (including EGM Goldfish) inherit the parent model (Auto / Composer / frontier), depleting Other Models allowance without Cost Guard limits.

## Updated model governance policy

Authoritative machine policy: `ecc-cherry-pick/model-policy.json` (applied twin under `docs/sdlc/ecc-reference/`).

| Role | Slug / rule |
|------|-------------|
| Parent | Prefer Auto |
| Default Matrix Task/agent | `grok-4.7-medium` (explicit; never omit/inherit) |
| Economy | `grok-4.7-low` — captain **use economy** for that spawn |
| Escalation | `gpt-6.2-sol-medium` — separate written approval for that spawn |
| Unavailable / unexpected | Stop; ask captain; no silent substitute |
| Captain pins | Closed-set allow-list only unless allowList extended in writing |

## Cost Guard

Documented in `ecc-cherry-pick/cost-guard.md` + JSON `costGuard`:

- Max 2 concurrent Matrix-controlled subagents
- Max 1 automatic retry per failed Task
- No nested subagents without captain auth (nested ≠ parallel top-level)
- Progressive context; prefer deterministic tooling
- Never skip EGM / security / verification / ERP / CompletionGate for cost

## Changed-file inventory (primary)

- `ecc-cherry-pick/model-policy.json` (new), `model-policy.md`, `cost-guard.md` (new), `ORIGIN.md`, `egm.md`
- `docs/sdlc/ecc-reference/` twins + `DECISIONS.md`, `EGM_REVIEW.md`, `MODEL_GOVERNANCE_ACCEPTANCE.md`, `GUARD_BYPASS_MATRIX.md`
- `agents/m4trix-*.md` + `.cursor/agents/m4trix-*.md` (20 agents): `model: grok-4.7-medium`
- `skills/egm-review`, `pipeline-product|module|patch|recovery`, `engineering-research` (+ `.cursor/skills` copies)
- `constitution/USER_RULES.md`, `constitution/project-rules/03-token-discipline.mdc`, `.cursor/rules/03-token-discipline.mdc`
- `README.md`, `HOW_MATRIX_WORKS.md`, `INSTALL.md`
- `bootstrap/MANIFEST.json`, `bootstrap/Test-ModelPolicy.ps1` (new), `bootstrap/smoke-tests.ps1`
- `hooks/m4trix-subagent-start.ps1` (deny-candidate allow-list body; still unregistered)

## Enforcement limitations

| Control | Level | Honest claim |
|---------|-------|--------------|
| Agent frontmatter allow-list | Executable static | Smoke + Test-ModelPolicy |
| Task `model` param / Cost Guard caps | Advisory process | Agent obedience |
| `m4trix-subagent-start.ps1` | Deny-candidate unregistered | Fail-open; not preventive until live-verified |
| Executed-model proof | Platform-dependent | Do not claim guaranteed verification |
| Non-Matrix Task types | Out of scope | Unless captain extends policy |

## Regression evidence

| Suite | Result |
|-------|--------|
| `bootstrap/Test-ModelPolicy.ps1` | PASS (scenarios 1–10 static/mocked) |
| `bootstrap/smoke-tests.ps1` | PASS (`RESULT: all checks passed`) |
| `Measure-AlwaysOnBytes.ps1` | WITHIN_BUDGET (12571 / 13804) |
| Live frontier/Auto/Composer model burn tests | **Not run** (expensive; need separate captain approval) |
| EGM Goldfish spawn | Executed with `model: grok-4.7-medium` (agent `d0e68681-9bdd-4a77-8293-51e30d52d2a8`) |

Unauthorized inherit paths removed from agents/skills/always-on one-liners; policy forbids omit/inherit.

## Installation / upgrade

See `INSTALL.md` → **Model governance / Cost Guard upgrade (existing projects)**:

1. Re-`apply-to-workspace` for project kits (dry-run if customized).
2. Captain-authorized `install-globals` (optional `-Fresh`) for machine globals.
3. Refresh pasted USER_RULES Tokens / models section.
4. Verify with `Test-ModelPolicy.ps1` + `smoke-tests.ps1`.

No VERSION bump / Fresh / T20 packaging in this change set.

## Before → after flow

```text
Before: Parent (Auto|Composer|frontier) → Task omit model / agent inherit → subagent = parent model
After:  Parent (any) → Task model=grok-4.7-medium (or captain economy/escalation) → Cost Guard caps → EGM still fresh isolated Goldfish
```

## Rollback

1. `git checkout` prior `agents/`, `model-policy*`, `cost-guard.md`, skills, USER_RULES, `03-token-discipline`, hooks stub.
2. Re-apply / re-install as captain directs.
3. Revert DECISIONS Model policy rows if rolling back the decision log entry.

## Final acceptance

| AC | Status |
|----|--------|
| Explicit authorized models for Matrix Tasks | Met |
| No known `model: inherit` on Matrix agents | Met |
| Cost Guard documented + static-tested | Met |
| EGM isolation preserved | Met |
| Executable vs advisory distinguished | Met |
| Upgrade + rollback instructions | Met |
| Deliverables in Captain DECISION | Met |

**Not claiming:** preventive hook enforcement, guaranteed executed-model telemetry, or live multi-parent burn tests.

## Fresh globals rollout

Captain accepted and authorized Fresh on 2026-12-10. Evidence + rollback: [`MODEL_GOVERNANCE_ROLLOUT.md`](MODEL_GOVERNANCE_ROLLOUT.md). Status: awaiting captain final acceptance of the rollout.
