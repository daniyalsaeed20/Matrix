# Design web/desktop — architecture

On-demand pack reference (PKG-DS / STK-001). Load when `design-web-desktop` is enabled. Not always-on.

## Role

Knowledge pack for **visual and interaction consistency** on web and desktop webviews. Implements the kit strategy in `docs/sdlc/DESIGN_SYSTEM.md` as pack rules + references.

| Owns | Does not own |
|------|----------------|
| Semantic token vocabulary & binding guidance (CSS/TS) | Flutter `ThemeData` catalog ownership (preserve M3 path) |
| Web/desktop pattern expectations (window chrome, forms, tables, palette) | Framework component implementation (→ svelte / flutter) |
| Citation policy (HIG / Fluent / WCAG) | Vendoring third-party design asset packs |
| Visual-evidence expectations for significant UI | Inventing product theme locks without captain |

## Activation (STK-002)

- Detect confidence is `none`; Compose **never** forces this pack from markers alone
- Enable when UI is significant on web/desktop stacks via captain `ExplicitEnable` / `ApprovedPacks`
- Compose with `svelte` / `typescript` / future `tauri` as present; may compose with `flutter` for shared semantic names only

## Surfaces

1. **Flutter** — preserve Material 3 + existing design-system / flutter implementer path  
2. **Web / Tauri (Svelte)** — CSS/TS tokens; desktop window patterns; WCAG-minded a11y  
3. **Native macOS** — platform controls / HIG rhythms (detailed macos-native pack lands later); this pack does not replace SwiftUI

## Consistency rule

One primary system per app surface. Cross-surface apps may share **semantic token names** with platform-specific bindings — not multiple unused component libraries.
