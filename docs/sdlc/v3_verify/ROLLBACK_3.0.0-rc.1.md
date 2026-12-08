# Rollback — from 3.0.0-rc.1 toward v2.0.0

## Preserve

- `dist/matrix-kit-2.0.0-src.zip` (authoritative v2 package)
- Git tag `v2.0.0` (do not delete)
- Pre-Fresh backup of `~/.cursor/m4trix/kit.json`, hooks, and USER_RULES if Fresh was ever run

## If RC was only packaged / checked out (no Fresh)

1. Continue using machine globals at 2.0.0.
2. Discard or archive the RC working tree / zip as needed.
3. No global rollback required.

## If captain ran Fresh to 3.0.0-rc.1

1. Stop agents using the RC globals.
2. Extract `dist/matrix-kit-2.0.0-src.zip` to a clean directory.
3. Captain runs (manually):

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "<extracted-2.0.0>\bootstrap\install-globals.ps1" -Fresh
```

4. Verify `~/.cursor/m4trix/kit.json` version `2.0.0` and expected agent count for v2.
5. Re-apply product workspaces only if captain intends (never automatic).

## Do not

- Force-push or rewrite shared history without captain order
- Delete the 2.0.0 zip
- Claim rollback succeeded without post-verify of kit.json + agents
