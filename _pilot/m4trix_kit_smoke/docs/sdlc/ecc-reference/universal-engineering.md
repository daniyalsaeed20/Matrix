# Universal engineering foundations

On-demand normative reference for **m4tr!x** stack packs, craft, and verifiers.  
**Not** an always-on rule — do not dump this into `00`–`05`. Load when designing packs, reviewing architecture fitness, or rejecting speculative work.

**Requirements:** UNI-001, UNI-002 · **Design:** DESIGN.md §2  
**Always-on craft summary:** `constitution/project-rules/04-code-craft.mdc` (decision hierarchy, ladder, surgical diffs). This file expands cross-stack principles packs must honour.

Patches may cite a **subset** of principles relevant to the change. Modules/products and new packs should treat the full set as defaults unless the captain records an exception in `DECISIONS.md`.

---

## Principles (UNI-001)

| Principle | Expectation |
|-----------|-------------|
| **Simplicity** | Smallest clear solution that meets the approved requirement. Prefer language/framework built-ins and existing project utilities over new frameworks. |
| **Architecture fitness** | Fit the established architecture and scale. Climb the Solution Escalation Ladder only as far as needed; Level-4 restructure needs captain approval. |
| **Readability** | Prefer clear names and structure over cleverness. Do not cut lines at the expense of maintainability. |
| **Reuse before create** | Search shared components/helpers/catalogs before adding duplicates or shadow variants. |
| **Type safety** | Use the stack’s type system honestly (nullability, boundaries, validated inputs). Do not weaken types to hide incomplete design. |
| **Separation of concerns** | Keep UI, domain, I/O, and infrastructure boundaries intentional. Do not smuggle business rules into adapters “for speed.” |
| **Secure defaults** | Fail closed at trust boundaries; no placeholder secrets; authz considered for sensitive surfaces. Delegate deep review to **m4trix-security** when risk warrants. |
| **Testability** | Structure so happy/fail/edge can be verified proportionately. Do not claim green without executed checks. |
| **Resource management** | Explicit lifetimes for handles, streams, subscriptions, DB connections, and locks — open/close, cancel, dispose paths are part of done. |
| **Dependency discipline** | Add dependencies only with a justified need; prefer existing deps; record licence/compat when packs introduce new ones. |
| **Accessibility** | Interactive UI meets project a11y bar (semantics, focus, contrast, motion restraint). Skip only for non-UI work. |
| **Backward compatibility** | Preserve working behaviour outside approved scope. Migrations are explicit; silent breakages are defects. |
| **Observability** | Errors and key outcomes are diagnosable (structured messages, no secret/PII leakage). Prefer evidence over guesswork when claiming status. |
| **Evidence-based change** | AC-sized claims; record what was verified; no false “tests passed”; visual/status honesty where UI evidence is required. |

---

## Anti-patterns (UNI-002) — hard stops

Reject or remediate these unless the captain accepts a **written** exception:

1. **Speculative layers** — unused interfaces, “future-proof” wrappers, premature microservices/modules without a current consumer.
2. **Unnecessary dependencies** — new packages/frameworks when built-ins or existing project deps suffice; unused installs left in the tree.
3. **Uncontrolled architecture expansion** — silent scale promotion (patch→module/product), new abstraction layers, or pipeline forks per stack without approval.
4. **Fix / regression thrash** — flip-flopping fixes that re-break protected behaviours; skipping or weakening tests to obtain green; ignoring Regression Lock / recovery budgets on multi-behaviour repairs.

Verifier posture: treat ignored thrash as fail → route to regression/recovery validators. Packs must not weaken these hard stops in stack-specific guidance.

---

## How packs and agents use this file

- Pack `references` may point here (or copy a short pack-local pointer) for architecture / coding / antiPatterns.
- **m4trix-verifier** / craft reviews: cite UNI ids when rejecting speculative or thrashy work.
- Prefer loading this on demand; do **not** grow always-on core bytes to restate these principles (CTX-001 / STK-006).

## Alignment

Complements (does not replace): `04-code-craft`, `01-production-bar`, `karpathy-principles.md`, `tdd-verify.md`, `security-checklist.md`, stack pack rules.
