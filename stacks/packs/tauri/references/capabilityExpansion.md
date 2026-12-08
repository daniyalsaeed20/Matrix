# Tauri — capability expansion hook (PKG-TA)

On-demand pack reference. Mechanical Guard adapter `tauri-capability` shipped in **T17**; keep instruction + evidence hooks.

## Rule

When a task **adds or expands** Tauri capabilities / allowlists / scopes:

1. Prefer the **smallest** capability set that satisfies the AC. Start from capability-minimal defaults.
2. Classify the change:
   - **High-risk class** (unrestricted FS, shell, open-external, broad HTTP, or equivalent) → **BLOCK** until captain records a `capabilityApprovals` fingerprint (before/after capability-set hash) in ACTIVE_TASK / DECISIONS.
   - **Narrow scoped expansion** (path-limited FS, specific HTTP hosts, single command) → **REVIEW** with ACTIVE_TASK acknowledgment of before/after hash and rationale.
3. Do **not** claim `done|accepted` with a high-risk expansion and no matching fingerprint.
4. Reductions that shrink privilege still record the new hash for audit continuity when practical.

## Severity (DESIGN §7.2)

| Check | Class | Signal |
|-------|-------|--------|
| tauri-capability | **BLOCK** (high-risk) / **REVIEW** (narrow) | Capability set hash changed without matching `capabilityApprovals` |

Never treat high-risk capability expansion as advisory-only (GRD-101).

## Out of scope for T09

- Automated capability hash scan / Guard validator implementation (T17)
- Tokio / SQLite pack enable policy (T10+)
