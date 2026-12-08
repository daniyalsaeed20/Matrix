# Captain-controlled Fresh activation — 3.0.0-rc.1

**Authorization:** Captain written go 2026-12-08 — controlled Fresh on this Windows development machine; remain release candidate; no stable 3.0.0 promotion; no production workspace apply.  
**Fresh executor:** After an initial captain-side attempt did not change disk globals, captain authorised the agent to run Fresh. Agent executed `install-globals.ps1 -Fresh` (no `-AutoApplyWorkspaces`).  
**Workspace apply:** **none** to production (disposable smoke only).  
**Fresh executed:** **YES** (2026-12-08). Post-verify **PASS** — `evidence/POST_FRESH_VERIFY.json`. Remains **3.0.0-rc.1** (not stable).

## Preflight (agent — completed before Fresh)

Live evidence under `_pilot/v3_activation/evidence/` (not historical placeholders).

| # | Check | Result |
|---|--------|--------|
| 1 | Captain acceptance of remediations + RC limitations | PASS — recorded in `evidence/PREFLIGHT_RESULT.json` |
| 2 | Source `VERSION` | `3.0.0-rc.1` |
| 3 | RC zip SHA-256 vs recorded integrity | **PASS** — `ed19917f4b23294d1f9bc3c315aa17e28209f3971dcde5f11f42ae7926f5f55e` (2061058 bytes) — `RC_ZIP_VERIFY.json` |
| 4 | RC corresponds to reviewed Git checkpoint | **PASS** — package content `afe14c88…`; working tree `b9fea7f…` is integrity-metadata refresh only — `GIT_CHECKPOINT.json` |
| 5 | v2.0.0 rollback package retained | **PASS** — `dist/matrix-kit-2.0.0-src.zip` (VERSION `2.0.0`, install-globals present) — `ROLLBACK_ZIP_VERIFY.json` |
| 6 | Pre-activation backup of captain globals | **PASS** — `evidence/pre-activation-backup-2026-12-08T163955Z/` (`kit.json`, `hooks.json`, `USER_RULES.md`, `cli-config.json`, `INVENTORY.json`) |
| 7 | Preserve unrelated Cursor config | Fresh removes **m4tr!x-managed** globals only; `hooks.json` merge preserves unrelated hooks; Cursor Settings User Rules outside the kit paste path are not auto-overwritten |
| 8 | `autoApplyWorkspaces` | Currently `false`; Fresh command **omits** `-AutoApplyWorkspaces` |
| 9 | Pre-Fresh machine globals | version `2.0.0`, agents **14**, skills 7 pipelines/bootstrap/egm/research |
| 10 | Scope | Globals only — no `apply-to-workspace` on product apps |

## Captain — run these steps now

Working directory: `E:\development\Matrix`  
Activate from the **live kit clone** (kitRoot already points here; VERSION `3.0.0-rc.1`). The RC zip is the integrity/archive reference; Fresh installs from this clone.

### 1. Activate globals (required — captain only)

```powershell
cd E:\development\Matrix
powershell -NoProfile -ExecutionPolicy Bypass -File .\bootstrap\install-globals.ps1 -Fresh
```

Do **not** pass `-AutoApplyWorkspaces`.  
Do **not** run ERP provision / machine toolchain installs as part of this activation.  
Do **not** apply v3 to existing production workspaces.

### 2. Reload Cursor

Fully reload the window (or restart Cursor) so agents, skills, and hooks reload.

### 3. Paste User Rules

1. Open Cursor → **Customize → Rules** (or Settings → Rules).
2. Paste **full** contents of:  
   `C:\Users\Datab\.cursor\m4trix\USER_RULES.md`
3. Save.

If you kept custom additions beyond the kit paste, merge them manually after pasting the kit copy. Pre-activation backup:  
`_pilot/v3_activation/evidence/pre-activation-backup-2026-12-08T163955Z/USER_RULES.md`

### 4. Attribution off

Turn **off** Cursor **Settings → Git & PRs → Attribution** (commit + PR).  
Older builds: **Settings → Agent → Attribution**.  
Confirm CLI flags remain false in `~/.cursor/cli-config.json` (`attributeCommitsToAgent` / `attributePRsToAgent`).

### 5. Confirm back to agent

Reply exactly:

```text
Fresh complete — verify 3.0.0-rc.1
```

Agent will then run post-activation verification (inventory, Guard, compose, ERP behavioural/gates, context budget, disposable smoke, rollback readiness) and record **new** evidence. Agent still will **not** apply any product workspace and will **not** promote to stable 3.0.0.

## Post-activation verify (completed)

See `POST_ACTIVATION_VERIFY.md` + `evidence/POST_FRESH_VERIFY.json`.

| Check | Observed |
|-------|----------|
| `kit.json` version | **3.0.0-rc.1** |
| Global agents | **20** |
| Skills | bootstrap-org, egm-review, engineering-research, pipeline-product/module/patch/recovery |
| Always-on core | **12480** ≤ 13804 |
| Guard / compose / registry / ERP | **PASS** (compose 52/52; Guard all; ERP behavioural 24) |
| ERP auto machine install | **Blocked** without captain approval record |
| Disposable smoke | **PASS**; cleaned up |
| Production apply | **none** |
| Rollback zip | retained |

## Rollback (if activation introduces a blocking regression)

See `dist/ROLLBACK_3.0.0-rc.1.md` and `docs/sdlc/v3_verify/ROLLBACK_3.0.0-rc.1.md`. Short form:

```powershell
# From extracted dist/matrix-kit-2.0.0-src.zip (or retained extracted tree):
powershell -NoProfile -ExecutionPolicy Bypass -File "<extracted-2.0.0>\bootstrap\install-globals.ps1" -Fresh
```

Then verify `~/.cursor/m4trix/kit.json` version `2.0.0` and agent inventory. Retain `dist/matrix-kit-2.0.0-src.zip`.

## Out of scope this activation

- Promoting `3.0.0-rc.1` → stable `3.0.0`
- Remote push / public release tags
- Applying v3 to existing production workspaces
- Live machine-level ERP toolchain installs
- New features, agents, packs, or architecture changes
- Claiming macOS / Swift / Apple FFI verification
