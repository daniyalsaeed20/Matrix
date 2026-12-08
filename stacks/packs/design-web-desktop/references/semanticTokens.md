# Design web/desktop — semantic tokens

Implements kit `DESIGN_SYSTEM.md` shared vocabulary. Apps bind these names to Flutter `ThemeData`, CSS variables, or SwiftUI styles.

| Category | Examples | Notes |
|----------|----------|-------|
| Colour | `color.bg.canvas`, `color.bg.surface`, `color.fg.primary`, `color.fg.muted`, `color.accent`, `color.danger`, `color.success`, `color.warning`, `color.border` | No one-off hex in features |
| Typography | `type.display`, `type.title`, `type.body`, `type.label`, `type.mono` | Platform-appropriate bindings |
| Spacing | `space.1`…`space.8` | Prefer 4/8-based scale |
| Radius | `radius.sm`, `radius.md`, `radius.lg` | Prefer fewer radii |
| Elevation | `elev.0`…`elev.2` | Prefer flat + subtle; avoid decorative multi-shadow |
| Motion | `motion.fast`, `motion.normal`, `motion.emphasis` + reduce-motion | Purposeful only |
| State | default, hover/focus, pressed, disabled, loading, empty, error | Required where interactive |

## Do / don't

| Do | Don't |
|----|-------|
| One primary system per surface | Mix M3 + random unused CSS kits |
| Semantic tokens | Feature-local colours |
| Cite HIG / Fluent / WCAG | Copy Apple Design Resource files into the repo |
| Honest `visualStatus` | Fabricate screenshots |
