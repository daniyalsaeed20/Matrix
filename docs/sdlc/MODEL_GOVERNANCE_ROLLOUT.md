# Rollout report — Model Governance and Cost Guard (Fresh globals)

| Field | Value |
|-------|-------|
| Date | 2026-12-10 |
| Captain | `Accept model governance` + Fresh globals / controlled rollout authorized |
| Kit version | `3.0.0-rc.1` |
| Kit root | `E:\development\Matrix` |
| Status | **Accepted** by captain (`accept model governance rollout`, 2026-12-10) |

## Pre-Fresh backup

| Item | Path |
|------|------|
| Backup root | `C:\Users\Datab\.cursor\m4trix-backups\pre-model-governance-20261210-202729` |
| Contents | `m4trix/`, `hooks.json`, `cli-config.json`, `hooks/`, `agents-m4trix/`, `skills-m4trix/`, `BACKUP_MANIFEST.txt` |
| Pre-Fresh global agents | 20 × `model: inherit` (0 × `grok-4.7-medium`) |

Installer also wrote hooks.json backups under `~/.cursor/hooks.json.m4trix-backup-*` during Fresh.

## Fresh globals execution

```text
bootstrap/install-globals.ps1 -Fresh
# autoApplyWorkspaces = False
# exit 0
```

- Removed prior m4tr!x-managed agents/skills/hooks/`~/.cursor/m4trix`
- Reinstalled 20 agents + pipeline/EGM/research/bootstrap skills + platform/session/workspace hooks
- `~/.cursor/m4trix/kit.json` → version `3.0.0-rc.1`, kitRoot `E:\development\Matrix`, `autoApplyWorkspaces: false`
- CLI attribution flags set `false` when `cli-config.json` present
- Unrelated hooks preserved via merge; `subagentStart` **not** registered
- No non-m4trix agents were present in `~/.cursor/agents` before Fresh (nothing unrelated to preserve there)

## Obsolete inheritance removed

| Surface | Before Fresh | After Fresh |
|---------|--------------|-------------|
| `~/.cursor/agents/m4trix-*.md` | 20 × `inherit` | 20 × `grok-4.7-medium` |
| Kit ↔ global frontmatter | diverge | **parity** |
| Global `egm-review` | N/A (old) | Task `model: grok-4.7-medium` required |
| `~/.cursor/m4trix/USER_RULES.md` | inherit one-liner | explicit medium + Cost Guard |
| Global skills teaching `model: inherit` | — | **none** |

## Authoritative policy parity (Fresh install = project upgrade SSOT)

| Artifact | Check |
|----------|-------|
| `ecc-cherry-pick/model-policy.{json,md}` ↔ `docs/sdlc/ecc-reference/` | SHA256 **match** |
| `ecc-cherry-pick/cost-guard.md` ↔ ecc-reference | SHA256 **match** |
| `apply-to-workspace -DryRun` on kit | Plan overwrites agents/rules/skills + copies `model-policy.json/md` + `cost-guard.md` |
| Default Matrix Task/agent model | `grok-4.7-medium` |

## Quality gates preserved

- EGM skill installed globally; isolation + no parent self-review retained
- ERP scripts present under `bootstrap/erp/`
- CompletionGate / Guard present under `bootstrap/guard/`
- Cost Guard: never skip quality gates for cost
- No live/frontier model tests run (not authorized)

## Verification evidence

| Suite | Result |
|-------|--------|
| `bootstrap/Test-ModelPolicy.ps1` | **PASS** |
| `bootstrap/Measure-AlwaysOnBytes.ps1` | **12571 ≤ 13804** WITHIN_BUDGET |
| `bootstrap/smoke-tests.ps1` | **PASS** (`RESULT: all checks passed`) |
| Post-Fresh global inherit scan | **0** inherit / **20** medium |
| Kit/global agent model parity | **PASS** |
| Global skills inherit scan | **PASS** (none) |
| Expensive live model tests | **Not run** (captain excluded) |
| Frontier escalation | **Not authorized / not used** |

## Enforcement limitations (unchanged honesty)

1. Task `model` + Cost Guard concurrency/retry = **advisory/process** (agent obedience).
2. `hooks/m4trix-subagent-start.ps1` allow-list body is a **deny-candidate** and remains **unregistered** in default `hooks.json` — not preventive.
3. Executed-model proof is **platform-dependent**; do not claim guaranteed runtime model telemetry.
4. Non-Matrix Task types remain out of scope unless captain extends policy.
5. Captain must **paste** refreshed User Rules from `~/.cursor/m4trix/USER_RULES.md` and **reload Cursor** for account-level paste + hooks to take effect in the IDE UI.

## Captain manual follow-ups (not agent-executed)

1. Paste `C:\Users\Datab\.cursor\m4trix\USER_RULES.md` into Cursor Rules.
2. Confirm Git/PR Attribution remains OFF.
3. Reload Cursor.
4. For other product workspaces: `apply-to-workspace.ps1 -Workspace "<root>"` (dry-run first if customized).

## Rollback

1. Stop using new globals if needed.
2. Restore from `C:\Users\Datab\.cursor\m4trix-backups\pre-model-governance-20261210-202729` (agents/skills/m4trix/hooks.json/cli-config as required).
3. Or re-run `install-globals.ps1 -Fresh` from a prior kit checkout that still had `model: inherit`.
4. Re-apply workspaces from the rolled-back kit root.
5. Re-paste USER_RULES from the restored `~/.cursor/m4trix/USER_RULES.md`.

## Changed-file inventory (this rollout session)

| Path | Change |
|------|--------|
| `docs/sdlc/DECISIONS.md` | Logged accept + Fresh authorization |
| `docs/sdlc/MODEL_GOVERNANCE_ROLLOUT.md` | This report |
| `docs/sdlc/.last-globals-backup-path.txt` | Backup path pointer |
| `~/.cursor/**` (machine) | Fresh-installed m4trix globals (not kit git) |

Prior implementation inventory remains in `docs/sdlc/MODEL_GOVERNANCE_ACCEPTANCE.md`.

## Final acceptance gate

Rollout verification is complete. **Awaiting captain:** `accept model governance rollout` (or equivalent).

No unrelated features or architecture changes were introduced in this rollout.
