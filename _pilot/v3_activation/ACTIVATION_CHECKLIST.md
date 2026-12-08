# Captain-controlled Fresh activation — 3.0.0-rc.1

**Agent must not run this.** Captain only.

## Preconditions

- [ ] Reviewed `docs/sdlc/v3_verify/CAPTAIN_SUMMARY.md` and `dist/RC_LIMITATIONS_3.0.0-rc.1.md`
- [ ] RC zip + checksum verified
- [ ] `dist/matrix-kit-2.0.0-src.zip` retained
- [ ] Backup `~/.cursor/m4trix/kit.json`, hooks, USER_RULES
- [ ] Cursor Attribution off; CLI attribution flags false (delivery voice)

## Activate

```powershell
# From the RC kit root (clone or extracted zip)
powershell -NoProfile -ExecutionPolicy Bypass -File ".\bootstrap\install-globals.ps1" -Fresh
```

Do **not** pass `-AutoApplyWorkspaces` unless deliberately intended.

## Post-activation verify

- [ ] `~/.cursor/m4trix/kit.json` version is `3.0.0-rc.1`
- [ ] Global agents count **20** (`m4trix-*.md`)
- [ ] Skills include product/module/patch/recovery + engineering-research + egm-review + ERP-aware pipeline notes
- [ ] Always-on core bytes ≤ 13804 (`bootstrap/Measure-AlwaysOnBytes.ps1`)
- [ ] `bootstrap/smoke-tests.ps1` PASS
- [ ] Guard fixture suite PASS
- [ ] Compose fixtures PASS
- [ ] Registry validate PASS
- [ ] ERP behavioural tests PASS
- [ ] No unexpected product workspace apply

## Stop

Stable **v3.0.0** and public release remain **not authorised** until a separate captain decision after macOS evidence and field soak as required.
