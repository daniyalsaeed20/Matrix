# Design web/desktop — testing / visual evidence

On-demand pack reference (PKG-DS + VIS-*). Not always-on.

## Significant UI

- Follow ui-designer → render → critique → refine
- Artifacts on disk; set `verificationEvidence.visualStatus` honestly
- `visually_verified` only with real artifacts and a non-static method
- Static analysis / widget tests alone ≠ visual pass
- Blocked or functionally_verified_visually_unverified must list limitations

## Pack / kit

- This pack’s own fixtures prove Compose activation behaviour — not product pixel perfection
- Kit pilot visual evidence (T18) lands under `_pilot/.../evidence/` when that task runs

## States

Cover loading / empty / error for interactive surfaces claimed done; disabled and focus where keyboard users hit them.
