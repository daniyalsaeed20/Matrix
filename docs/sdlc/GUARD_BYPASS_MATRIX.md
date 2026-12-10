# Guard bypass matrix (T10 / T17 / RB-08 / GRD-003 / GRD-103)

Honest inventory of how Guard and hooks can be skipped. **Never claim unbypassable security.** Adapters do **not** prove absence of vulnerabilities or correct FFI memory safety.

## Enforcement levels (reminder)

| Level | Mechanism | Effect |
|-------|-----------|--------|
| Preventive | Cursor deny hooks (`beforeShellExecution`, `preToolUse`, `subagentStart`) **only when live-verified** | Blocks specific tool/shell actions |
| Completion-blocking | `Invoke-CompletionGate.ps1` + pipelines/verifier refuse done while `ok=false` | Process gate (model + script) |
| Advisory | `sessionStart` / `workspaceOpen`; ADVISORY severity checks | Reminders / warnings only |

## Bypass / limitation matrix

| Path | Level affected | Mandatory? | Status | Mitigation / documentation |
|------|----------------|------------|--------|----------------------------|
| Agent edits files via Write/StrReplace without running shell | Preventive shell hooks | N/A if hooks unregistered | Always possible | Completion gate still required before done; scope/`filesChanged` checked |
| Model ignores pipeline/verifier instructions and sets `status=done` without running gate | Completion-blocking | Yes for release process | Bypassable by non-compliant agent | Verifier checklist; captain accept procedure; eval refuses ok=false |
| Hook event not fired / unsupported in local Cursor build | Preventive | No until verified | **unverified_in_this_environment** for deny candidates (T1/T10 probe) | Fallback: completion-blocking + this matrix; do not claim preventive |
| Hook script crash / timeout without `failClosed: true` | Preventive | If registered | Fail-open (platform default) | Prefer failClosed only where justified; document when used |
| Parent agent claims specialist ran without Task/subagent evidence | Completion / routing | Yes when routing present | Rejected by routing validator | Parent impersonation fixtures |
| Empty or missing evidence on done/accepted | Completion | Yes | Fail closed by task-state + completion | Negative fixtures |
| Missing `approval.at` on done/accepted | Completion | Yes | Fail closed | Negative fixture |
| `approval.by` not `captain` (self-approve) | Approval (T11) | Yes | Fail closed | `invalid-approval-self-approve` fixture |
| Missing / stale `specFingerprint` or `scopeFingerprint` | Approval (T11) | Yes | Fail closed | stale-spec / scope-change / missing-fp fixtures |
| Critical/High treated as “passed” via risk-accept | Policy (VER-003) | Yes | Process / verifier | Agents + EGM Blocking policy; not a crypto gate |
| `egm.blockingOpen=true` on done/accepted | Completion | Yes when EGM required path | Fail closed | Negative fixture |
| Recovery over budget without escalation.reported | Completion | When recovery active | Fail closed | Negative fixture |
| `filesChanged` outside `permittedPaths` | Completion | Yes when claiming done with changes | Fail closed | Negative fixture |
| Undocumented silent skip of mandatory validators | All | Yes (RB-08 / GRD-103) | **Release blocker** if found | Keep this matrix complete; no silent holes |
| `install-globals -Fresh` during WIP v3 tasks | Policy / selective shell | Forbidden (ISO-002) | Script candidate `m4trix-before-shell.ps1` (unregistered by default) | Captain override only; no WIP Fresh |
| T17 adapters idle when ACTIVE_TASK signal fields absent | Completion (auto-resolve) | When stacks/flags present | Fail closed only if fields set; otherwise idle `ok=true` | Agents must set signal fields (`schemaChanged`, `capabilitySetChanged`, …); instruction residual if omitted |
| REVIEW finding cleared via `guardReviewAcks` | REVIEW severity | Process | Ack with `by=captain\|verifier` + `at` passes gate | Not a security proof; high-risk Tauri never ADVISORY / never review-only without captain `capabilityApprovals` |
| Agent/self `by` on tech/capability/native approvals | GRD-102 | Yes | Fail closed | Self-approve fixtures |
| stack-registry only validates kit/override registry path | stack-registry | When `stacks` present | Mechanical schema/files only | Does not scan product app trees beyond registry path |
| composition / arch / concurrency / perf / licence heuristics | Named adapters | When task fields set | Fixture-oriented signals — **no full-repo scan** (NFR-103) | Residual: agent can omit `compositionConflicts` / `licenceFindings` / flags |
| ipc-interop-contract / db-migration / csp / platform-verify | Named adapters | When packs/flags set | Contract **presence** / flag honesty only | Semantic FFI correctness / vuln absence = REVIEW / out of adapter scope |
| rule-scope ADVISORY notes | rule-scope | Optional | Warnings only unless `ruleScopeViolations` + block claim | Always-on byte budget still measured separately |
| Skipping auto-resolved T17 validators via `-SkipAutoValidators` | CompletionGate | Test/explicit only | Bypassable by caller | Pipelines must not use Skip for real done claims |
| Severity omitted on pre-T17 checks | Result schema | No | Backward compatible | New adapters set `severity` |

## T17 adapters (mechanical plugs)

| Validator | Severity classes | Mechanical? | Residual honesty |
|-----------|------------------|-------------|------------------|
| stack-registry | BLOCK | Yes (Validate-StackRegistry) | Kit/override registry only |
| stack-composition | BLOCK / REVIEW | Task field signals | Conflicts must be recorded on task |
| technology-approval | BLOCK | techApprovals fingerprints | Pending packs without field → idle |
| dependency-licence | BLOCK / REVIEW | licenceFindings | Unlisted deps not scanned |
| arch-boundary | REVIEW | archBoundaryViolations | Patterns not auto-detected from repo |
| ipc-interop-contract | BLOCK | interopContracts presence | Not memory-safety proof |
| tauri-capability | BLOCK high / REVIEW narrow | capabilityApprovals hashes | Hash must be supplied honestly |
| csp-policy | BLOCK / REVIEW | cspFinding | No silent CSP scrape of conf |
| unsafe-rust | REVIEW | unsafeRustAdded + note + ack | Diff not scanned for `unsafe` |
| db-migration | BLOCK | schemaChanged + migrationEvidence | Schema diffs not inferred |
| concurrency-risk | REVIEW | concurrencyRiskFlag + ack | Heuristic flag only |
| native-permission | BLOCK | sensitiveNativeApis + nativeApiApprovals | API use not auto-detected |
| performance-evidence | REVIEW | perfRisk + measurements / ack | No profiler integration |
| platform-verify | BLOCK | platformVerification honesty | False-pass when unsupportedOnHost |
| rule-scope | ADVISORY / BLOCK | ruleScopeViolations / notes | Always-on placement not fully enumerated |
| visual / regression / routing | (existing) | Existing T2–T9 plugs | Unchanged |

## Default kit registration

`hooks/hooks.json` registers **only**:

- `workspaceOpen` → `m4trix-workspace-open.ps1` (advisory)
- `sessionStart` → `m4trix-session-start.ps1` (advisory)

Scripts present but **not** registered until live-verified:

- `m4trix-before-shell.ps1`
- `m4trix-pre-tool-use.ps1`
- `m4trix-subagent-start.ps1` (allow-list deny-candidate for Matrix models per `model-policy.json`; fail-open if unregistered/unparsed — do not claim preventive Cost Guard)

## Gate command

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File bootstrap/guard/Invoke-CompletionGate.ps1 `
  -TaskPath docs/sdlc/ACTIVE_TASK.json
```

## Related

- DESIGN §7 Guard enforcement
- REQUIREMENTS GRD-003, GRD-100…103, RB-08
- `_pilot/v2_baseline/HOOK_PROBE.json`
- `_pilot/guard_complete_eval/`
