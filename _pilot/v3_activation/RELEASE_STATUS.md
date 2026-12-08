# 3.0.0-rc.1 activation status

| Field | Value |
|-------|-------|
| Release designation | **3.0.0-rc.1** (release candidate — not stable 3.0.0) |
| Packaging | Complete — `dist/matrix-kit-3.0.0-rc.1-src.zip` |
| SHA-256 preflight | **PASS** `ed19917f4b23294d1f9bc3c315aa17e28209f3971dcde5f11f42ae7926f5f55e` |
| Captain Fresh authorisation | **YES** (2026-12-08) |
| Fresh executor | Agent at captain request (`install-globals.ps1 -Fresh`) |
| Fresh effective on disk | **YES** |
| Post-activation verify | **PASS** — `evidence/POST_FRESH_VERIFY.json` |
| Machine globals version | **3.0.0-rc.1** |
| Global agents | **20** |
| Auto-apply workspaces | **false** |
| Production workspace apply | **NOT performed** |
| Disposable smoke | **PASS** (temp apply + cleanup) |
| Stable promotion | **NOT AUTHORISED** — remain RC |
| Rollback zip | `dist/matrix-kit-2.0.0-src.zip` retained |

## Captain follow-ups (manual)

1. Reload Cursor so hooks/agents reload.
2. Paste `C:\Users\Datab\.cursor\m4trix\USER_RULES.md` into Cursor Rules if not already.
3. Keep Attribution off.
