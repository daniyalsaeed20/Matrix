# Rollback — m4tr!x 3.0.0

## Prefer

1. Keep `dist/matrix-kit-2.0.0-src.zip` (stable prior) and/or `dist/matrix-kit-3.0.0-rc.1-src.zip`.
2. Extract the chosen zip to a clean folder.
3. From that folder:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\bootstrap\install-globals.ps1 -Fresh
```

4. Re-apply product workspaces from that kit root (DryRun first if `docs/sdlc` is customized).
5. Re-paste User Rules from the restored `~/.cursor/m4trix/USER_RULES.md`.

## Git

```text
git checkout v2.0.0
# or: git checkout v3.0.0-rc.1
```

Then install/apply from that tree.

## Model governance only

If rolling back only Cost Guard / model pins: restore agents + `ecc-cherry-pick/model-policy*` + `cost-guard.md` from `v3.0.0-rc.1` or `v2.0.0`, re-apply / Fresh, and re-paste USER_RULES.

Pre-Fresh machine backup from the 3.0 governance cutover (this captain machine):  
`C:\Users\Datab\.cursor\m4trix-backups\pre-model-governance-20261210-202729`
