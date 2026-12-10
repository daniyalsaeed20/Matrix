# Model / reasoning policy (reference)

On-demand. Always-on one-liners: `constitution/project-rules/03-token-discipline.mdc` and `constitution/USER_RULES.md` (Tokens / models).  
**Authoritative machine policy:** `ecc-cherry-pick/model-policy.json` (copied to `docs/sdlc/ecc-reference/model-policy.json` on apply).  
**Authoritative decision log:** `docs/sdlc/DECISIONS.md` → Model policy section.  
**Cost Guard:** `ecc-cherry-pick/cost-guard.md`.

## Defaults

| Role | Default | Override |
|------|---------|----------|
| Parent / captain chat | Prefer **Auto** (Cost when available) | Captain explicit pin (parent chat only) |
| Matrix-controlled Task / agent | `grok-4.7-medium` (explicit; never `inherit`) | Captain **use economy** → `grok-4.7-low` **for that spawn**; separate written approval → `gpt-6.2-sol-medium` **for that spawn** |
| Forbidden | Omitting Task `model`; `model: inherit`; silent substitute; Matrix slug outside closed `allowList` unless captain extends `allowList` in writing | — |

## Rules

1. **Never inherit.** All `agents/m4trix-*.md` frontmatter must declare an allow-listed slug (default `grok-4.7-medium`).
2. **Always pass Task `model`** for Matrix-controlled subagents when the Task interface supports it. Per Cursor Task interface docs, **omitting** `model` uses the **parent** model. That is the unsafe-inheritance premise Matrix removes. Agent frontmatter does **not** waive the requirement to pass Task `model` explicitly. Matrix treats omit/`inherit` as a **policy defect** regardless of whether a future platform build also applies frontmatter.
3. Validate the chosen slug against the current platform allow-list **and** `model-policy.json` `allowList`. If unavailable → **stop** and ask the captain. **Never** silently substitute another model. Captain written pins for Matrix Tasks are **closed-set** (allow-list only) unless the captain extends `allowList` in `DECISIONS.md`.
4. Economy (`grok-4.7-low`) only when the captain writes **use economy** **for that spawn** (not sticky across later spawns).
5. Escalation candidate (`gpt-6.2-sol-medium`) only with **separate** written captain approval for that spawn.
6. Standing authorization: Captain DECISION 2026-12-10 authorizes Matrix to pass Task `model` using the **default** `grok-4.7-medium` without per-spawn re-approval. Economy and escalation still require the gates in rules 4–5. A deny-candidate hook that only checks `allowList` membership is **not** a substitute for those phrase/approval gates.
7. Prefer **Auto** for parent work; optimize **cost per correctly verified task**, not shorter answers that skip verification.
8. This file is **not** an always-on rule. Do not copy the full table into `00`–`05`.
9. Unavailable token/cost telemetry stays `unavailable` (CTX-003) — never invent improvement %.
10. Where platform evidence of the executed model exists, record it. If the platform prevents verification, report the limitation — do **not** claim enforcement as guaranteed.

## Spot-check

- No `model: inherit` under `agents/m4trix-*.md`.
- Default frontmatter / Task requests use `grok-4.7-medium` unless captain authorized economy or escalation.
- `bootstrap/Test-ModelPolicy.ps1` and smoke tests stay green.
