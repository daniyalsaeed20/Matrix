# Tauri — CSP policy hook (PKG-TA)

On-demand pack reference. Mechanical Guard adapter `csp-policy` shipped in **T17**; keep instruction + evidence hooks.

## Rule

Tauri apps under this pack must ship a **restricted CSP**:

1. CSP must remain **enabled** (non-disabled).
2. Allowlists must be **documented** (what hosts/schemes/inline exceptions exist and why).
3. The following without written captain/security justification → **BLOCK** or **REVIEW**:
   - empty or wildcard-permissive CSP that effectively trusts the world
   - `dangerousDisableAssetCspModification` (or equivalent dangerous CSP bypass flags)
   - intentional CSP disable “to make assets load”
4. Record justification + residual risk in ACTIVE_TASK when any exception is captain-approved.

## Severity (DESIGN §7.2)

| Check | Class | Signal |
|-------|-------|--------|
| csp-policy | **BLOCK/REVIEW** | CSP missing, disabled, or dangerous-permissive without justification |

## Out of scope for T09

- Automated `tauri.conf.json` CSP lint adapter (T17)
