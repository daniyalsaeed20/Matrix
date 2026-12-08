# Backlog — m4tr!x

Derived ideas only. Captain pulls items on command. Agents must not implement from here without an explicit order.

**Ordered v3.0 implementation registry:** [`V3_TASKS.md`](V3_TASKS.md) (**Locked** 2026-12-08 — captain `approve product spec for backlog`). Do not implement from this table alone; use `Start Task Txx`.  
**Historical v2.0 registry:** [`V2_TASKS.md`](V2_TASKS.md) (Locked 2026-11-25). Do not duplicate full task defs here.

| ID | Title | Source | Scale | Status | Notes |
|----|-------|--------|-------|--------|-------|
| BL-001 | Optional telemetry exporter for token/cost when Cursor exposes stable APIs | v2 planning | patch | parked | CTX-003 covers unavailable metrics; do not block RC |
| BL-002 | Golden-test / screenshot CI for kit UI fixtures beyond manual visualStatus | v2 planning | module | parked | After T9 if captain wants stronger automation |
| BL-003 | Expand real-world pilot corpus beyond initial two apps | v2 T14 follow-on | module | parked | Requires separate app auth; kit scaffolding lives in `_pilot/v2_real_pilots/` |
| BL-004 | Re-fire optional live Cursor procedures (routing/UI/visual/deny) when isolation proven | T13 residual | patch | parked | T13 marked live status incomplete; not a release blocker |
| BL-005 | REL-002 install/migration fixtures (RB-09) | T15 | module | done | Closed by `_pilot/v2_migration/` under T15 |
| BL-006 | Formal close-out note for historical T16 ACTIVE_TASK vs live globals 2.0.0 | v3 audit | patch | parked | Audit notes live kit.json 2.0.0; optional docs hygiene |
| BL-007 | Optional m4trix-performance agent | v3 DESIGN D-01 | patch | parked | Confirmed parked at product-spec lock; activate only on separate captain order |

## Status values

`parked` | `ready` | `in_progress` | `done` | `wontfix`
