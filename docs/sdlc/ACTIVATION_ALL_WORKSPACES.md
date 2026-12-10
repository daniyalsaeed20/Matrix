# Activation report — latest Matrix across all applied workspaces

| Field | Value |
|-------|-------|
| Date | 2026-12-10 |
| Captain | `accept model governance rollout` + activate latest Matrix across all workspaces |
| Kit | `3.0.0-rc.1` @ `E:\development\Matrix` |
| Globals | Fresh already done earlier; re-install with `-AutoApplyWorkspaces` |

## Acceptance

Model governance rollout **accepted**. Prior evidence: [`MODEL_GOVERNANCE_ROLLOUT.md`](MODEL_GOVERNANCE_ROLLOUT.md).

## Scope of activation

All workspaces under `E:\development` that already had `docs/sdlc/.m4trix-kit.json` were re-applied from the current kit (overwrite `m4trix-*` agents/rules/skills + ecc-reference model policy / Cost Guard). Existing customized SDLC docs were skipped per apply merge policy.

| Workspace | Prior → new | Stacks after | Agents `grok-4.7-medium` | Model policy |
|-----------|-------------|--------------|--------------------------|--------------|
| `E:\development\DocumentExtractionEngine` | 2.0.0 → **3.0.0-rc.1** | python | 11/11 medium | yes |
| `E:\development\Matrix` | 3.0.0-rc.1 → **3.0.0-rc.1** | nodejs,typescript,svelte,flutter,firebase,python | 20/20 medium | yes |
| `E:\development\OpenJarvis` | 3.0.0-rc.1 → **3.0.0-rc.1** | python,typescript,rust,tokio,sqlite,design-web-desktop,tauri,sqlite-fts5 (+ Swift deferred preserved) | 15/15 medium | yes |
| `E:\development\veridemand` | 2.0.0 → **3.0.0-rc.1** | flutter,firebase,python | 13/13 medium | yes |
| `E:\development\WebIntelligence` | 2.0.0 → **3.0.0-rc.1** | python,typescript | 12/12 medium | yes |
| `E:\development\Matrix\_pilot\m4trix_kit_smoke` | 2.0.0 → **3.0.0-rc.1** | flutter | medium, no inherit | yes |
| `E:\development\Matrix\_pilot\mixed_stack_smoke` | 2.0.0 → **3.0.0-rc.1** | flutter,nodejs | medium, no inherit | yes |

**Result:** all listed workspaces exit 0, version `3.0.0-rc.1`, inherit = 0, `docs/sdlc/ecc-reference/model-policy.json` + `cost-guard.md` present.

## Upgrade continuity (OpenJarvis)

Re-apply without pack preservation would have dropped approval-gated packs (tauri / sqlite-fts5 / etc.). Surgical continuity shipped:

1. [`bootstrap/apply-to-workspace.ps1`](../../bootstrap/apply-to-workspace.ps1) — reads prior marker `stacks` as `ApprovedPacks`/`ExplicitEnable`; preserves `pendingStacksDeferred` + `stackEnableNote`.
2. [`bootstrap/Compose-Stacks.ps1`](../../bootstrap/Compose-Stacks.ps1) — approved packs join candidates even when detect is weak (`marker-preserve:`), so prior captain enables are not lost on upgrade.

OpenJarvis marker after apply retains deferred Swift packs and original `stackEnableNote`.

## Globals / auto-apply

```text
install-globals.ps1 -AutoApplyWorkspaces   # no Fresh
```

`~/.cursor/m4trix/kit.json`:

- `version`: `3.0.0-rc.1`
- `autoApplyWorkspaces`: **true**

**Note:** `workspaceOpen` auto-apply only targets projects **missing** a marker (and skips the kit clone). Existing marked workspaces were upgraded by the explicit apply loop above, not by the open hook.

## Verification

| Check | Result |
|-------|--------|
| Per-workspace apply exit 0 | PASS |
| Marker version `3.0.0-rc.1` | PASS (all 7) |
| No `model: inherit` in workspace agents | PASS |
| Model policy + Cost Guard copied | PASS |
| `Test-ModelPolicy.ps1` after Compose tweak | PASS |
| Live / frontier model tests | Not run (not authorized) |

## Captain manual follow-ups

1. Paste refreshed User Rules from `~\.cursor\m4trix\USER_RULES.md` if not already.
2. Reload Cursor so hooks / agents refresh.
3. Unmarked future projects may auto-apply on open while `autoApplyWorkspaces=true`. Turn off by re-running `install-globals.ps1` without `-AutoApplyWorkspaces` if desired.

## Rollback

1. Workspace: restore prior `.cursor` + `docs/sdlc/.m4trix-kit.json` from git / backup; or apply from an older kit checkout.
2. Globals: restore `C:\Users\Datab\.cursor\m4trix-backups\pre-model-governance-20261210-202729` or re-`Fresh` from prior kit; set `autoApplyWorkspaces` false by installing without the switch.
3. OpenJarvis pack set: re-apply from kit that still has marker-preserve behavior, or re-enable packs via captain-approved Compose `ApprovedPacks`.

## Changed files (this activation)

| Path | Change |
|------|--------|
| `bootstrap/apply-to-workspace.ps1` | Preserve marker packs / deferred notes on re-apply |
| `bootstrap/Compose-Stacks.ps1` | `marker-preserve` for approved packs without detect |
| `docs/sdlc/DECISIONS.md` | Acceptance + activation log |
| `docs/sdlc/MODEL_GOVERNANCE_ROLLOUT.md` | Status → Accepted |
| `docs/sdlc/ACTIVATION_ALL_WORKSPACES.md` | This report |
| Applied workspaces `.cursor/**` + markers | Upgraded to `3.0.0-rc.1` + model governance |
| `~/.cursor/m4trix/kit.json` | `autoApplyWorkspaces: true` |
