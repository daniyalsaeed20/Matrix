# Design System Strategy — M4TR!X v3.0 (kit + multi-surface)

**Status:** Locked (kit strategy — not a product app theme lock)  
**Last updated:** 2026-12-08  
**Locked by:** captain `approve product spec for backlog` (2026-12-08)  
**Owners:** m4trix-design-system (tokens/catalog/motion policy); m4trix-ui-designer (journeys/critique); implementers (framework code)

## Purpose

Define how m4tr!x guides **visual and interaction consistency** across:

1. **Flutter / Material 3** (preserved, production-proven path)  
2. **Web & desktop webviews** (Svelte / Tauri)  
3. **Native macOS** (SwiftUI/AppKit patterns)

This document is the kit’s design-system **strategy**. Per-application token tables still live in that app’s `docs/sdlc/DESIGN_SYSTEM.md` after apply.

## Non-negotiables

- Preserve existing Material Design 3 functionality and Flutter theme catalog practices.  
- Do **not** install multiple competing UI frameworks or generate unused component libraries.  
- Do **not** embed or redistribute **Apple Design Resources** (mock-up licence only). Cite [Human Interface Guidelines](https://developer.apple.com/design/human-interface-guidelines/) as principles.  
- Cite Fluent 2 and WCAG 2.2 as references; do not vendor their asset packs into the kit.  
- Significant UI requires render → critique → honest `visualStatus` (v2 VIS-*).  
- Design consistency is mandatory within a chosen surface; cross-surface apps may share **semantic token names** with platform-specific bindings.

## Semantic token model (shared vocabulary)

Apps map these semantics to Flutter `ThemeData`, CSS variables, or SwiftUI styles:

| Category | Examples | Notes |
|----------|----------|-------|
| Colour | `color.bg.canvas`, `color.bg.surface`, `color.fg.primary`, `color.fg.muted`, `color.accent`, `color.danger`, `color.success`, `color.warning`, `color.border` | No one-off hex in features |
| Typography | `type.display`, `type.title`, `type.body`, `type.label`, `type.mono` | Expressive fonts OK; avoid default Inter/Roboto/Arial stacks on branded web/desktop marketing surfaces; native apps follow platform type |
| Spacing | `space.1`…`space.8` scale | 4/8-based |
| Radius | `radius.sm|md|lg` | Prefer fewer radii |
| Elevation | `elev.0`…`elev.2` | Prefer flat + subtle; avoid decorative multi-shadow |
| Motion | `motion.fast|normal|emphasis` + reduce-motion | Purposeful only |
| State | default, hover/focus, pressed, disabled, loading, empty, error | Required where interactive |

## Surface-specific guidance

### Flutter (preserve)

- Material 3 + existing `m4trix-design-system` / flutter implementer path.  
- Reuse catalog components; stack-flutter-reusability remains in force.

### Web / Tauri (Svelte)

- Centralise tokens (CSS variables or TS token module) — single source.  
- Prefer simple layout primitives over card chrome; cards only for interaction containers.  
- Desktop window layouts: title/command areas, settings, dialogs, tables, forms, command palette patterns documented in pack references.  
- Accessibility: keyboard order, focus rings, contrast, semantics; WCAG-minded.  
- Responsive: usable down to constrained window sizes; no clipped primary actions.

### Native macOS

- Prefer platform controls and HIG layout rhythms over faux-web chrome.  
- Respect system materials/typography where appropriate.  
- Permission-denied and settings UX are part of the design surface.

## Component catalog expectations (per app)

Document only components the app actually ships:

- Buttons (primary/secondary/destructive/disabled)  
- Text fields / forms / validation  
- Navigation / window chrome  
- Settings sections  
- Dialogs / confirmations  
- Tables / lists  
- Command palette (desktop)  
- Empty / loading / error  

Motion: 2–3 intentional motions for visually led work; none decorative.

## Visual verification

- Significant UI: ui-designer path + artifacts on disk.  
- Kit pilot (T18): evidence under `_pilot/v3_desktop_reference/evidence/`.  
- Static analysis ≠ visual pass.

## Do / Don’t

| Do | Don’t |
|----|-------|
| One primary system per app surface | Mix M3 + random CSS framework kits unused |
| Semantic tokens | One-off colours in feature files |
| Cite HIG/Fluent/WCAG | Copy Apple design resource files into repo |
| Honest visualStatus | Fabricate screenshots |

## Approval

- [x] Captain locked design-system strategy with product spec — 2026-12-08 (`approve product spec for backlog`)  
- [x] Per-app theme lock remains a separate gate when building real products
