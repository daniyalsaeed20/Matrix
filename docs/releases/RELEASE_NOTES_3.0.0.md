# m4tr!x v3.0.0 — release notes

Stable source release of the m4tr!x org kit. Promotes the verified `3.0.0-rc.1` line (stack composition, ERP, Guard adapters, desktop packs) and adds **model governance + Cost Guard** after captain-tested Fresh globals and multi-workspace activation.

Publishing this tag does **not** by itself activate machine globals. Run `install-globals.ps1 -Fresh` (or re-apply workspaces) from this tag when cutover is intended.

## Highlights

- **Stack composition** — `Compose-Stacks.ps1` + registry validation; selective pack merge
- **Specialists** — 20 `m4trix-*` agents including rust / sqlite / svelte / swift / tauri / typescript
- **ERP** — environment readiness pack + Guard `env-readiness` with captain-approved install records
- **Guard** — stack/arch adapters (CSP, concurrency, DB migration, licence, env-readiness, …)
- **Model governance** — Matrix Tasks default to explicit `grok-4.7-medium` (never `inherit`); economy / escalation only with captain gates; SSOT `model-policy.json`
- **Cost Guard** — max 2 concurrent Matrix subagents, 1 auto-retry, no nested without auth; never skip EGM/ERP/quality gates for cost
- **Upgrade continuity** — re-apply preserves prior marker-approved packs (`marker-preserve`) and deferred notes
- **Desktop pilot** — disposable Tauri/SQLite reference + Windows native verify evidence; DEP-01 remediated
- **Docs** — `HOW_MATRIX_WORKS.md`, `INSTALL.md`, `README.md` aligned to 3.0.0

## Limitations (honest)

- Native **macOS** / Swift / FFI field verification still outstanding
- Token/cost comparison telemetry unavailable (CTX-003) — do not invent % savings
- Cost Guard concurrency / Task `model` obedience is **process/advisory**; `subagentStart` allow-list remains an unregistered deny-candidate (not preventive)
- Guard remains a process gate (see `docs/sdlc/GUARD_BYPASS_MATRIX.md`)

## Install

From this tag or the attached source zip:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\bootstrap\install-globals.ps1 -Fresh
```

Then paste `~/.cursor/m4trix/USER_RULES.md`, turn **off** Git/PR Attribution, reload Cursor, and apply to workspaces (DryRun first when `docs/sdlc` already exists).

`-AutoApplyWorkspaces` only auto-applies **unmarked** projects on open.

## Verification

- `bootstrap/Test-ModelPolicy.ps1`
- `bootstrap/smoke-tests.ps1`
- `bootstrap/Measure-AlwaysOnBytes.ps1` (always-on ≤13804)
- Packaging: `bootstrap/package-source.ps1` → `matrix-kit-3.0.0-src.zip`
- Activation evidence: `docs/sdlc/MODEL_GOVERNANCE_ROLLOUT.md`, `docs/sdlc/ACTIVATION_ALL_WORKSPACES.md`

## Rollback

Retain `dist/matrix-kit-2.0.0-src.zip` (and/or prior `3.0.0-rc.1` zip). See [`ROLLBACK_3.0.0.md`](ROLLBACK_3.0.0.md).
