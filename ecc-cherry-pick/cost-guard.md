# Cost Guard (reference)

On-demand. Machine limits: `ecc-cherry-pick/model-policy.json` → `costGuard`.  
Model selection: `ecc-cherry-pick/model-policy.md`. Context load: `03-token-discipline`.

## Purpose

Prevent unnecessary agent spawning, repeated research, redundant context loading, uncontrolled retries, unauthorized model escalation, and excessive parallel execution — **without** skipping EGM, security, verification, ERP, CompletionGate, or other mandatory quality gates.

## Default limits

| Limit | Value |
|-------|-------|
| Concurrent Matrix-controlled subagents | **2** max |
| Automatic retries per failed Task | **1** max; further retries need captain |
| Nested subagents | **Forbidden** without captain authorization (**nested** = a Matrix subagent spawning another subagent; parallel top-level specialists queued by the parent are not nested) |
| Context | Progressive load; minimum task-specific context |
| Tooling | Prefer deterministic scripts (Guard, smoke, Evaluate-Routing, Test-ModelPolicy) over LLM reasoning where appropriate |
| Model escalation | Stop; require separate written captain approval |

## Spawning discipline

1. Spawn Matrix Task agents only when routing / pipeline / EGM requires them (or captain names them).
2. When more than two mandatory specialists are required, run at most two concurrent; queue the rest sequentially.
3. Do **not** replace independent EGM Goldfish review with parent-agent self-review.
4. Do **not** re-run research or re-load full PRD/history without a concrete reason.
5. One automatic retry on Task failure; if that fails, stop and report — do not loop.
6. Nested auth requires captain writing that names **nested subagents** (or equivalent). Parallel top-level Matrix Tasks (e.g. optional second EGM security Goldfish, queued mandatory specialists) follow the concurrency cap, not the nested rule.

## Enforcement honesty

| Control | Level |
|---------|-------|
| Agent frontmatter allow-list | Executable static (smoke / Test-ModelPolicy) |
| Task `model` param + spawn caps | Advisory / process (agent obedience) |
| `subagentStart` deny hook | Deny-candidate; **unregistered** until live-verified |
| Executed-model proof | Platform-dependent; honest limitation if unavailable |

Never claim Cost Guard as unbypassable security.
