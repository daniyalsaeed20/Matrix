# Design web/desktop — coding

On-demand pack reference (PKG-DS). Not always-on.

## Token usage

- Map features to semantic tokens (`color.*`, `type.*`, `space.*`, `radius.*`, `elev.*`, `motion.*`) — see `semanticTokens.md`
- Prefer a single token module or CSS custom-property sheet per app; no scattered hex
- Expressive fonts OK on branded web/desktop marketing; avoid default Inter/Roboto/Arial stacks there; native apps follow platform type

## Layout & chrome

- Prefer simple layout primitives over decorative card chrome
- Cards only when they contain a user interaction; if border/shadow/radius add nothing to understanding, drop them
- Desktop: title/command areas, settings sections, dialogs, tables, forms, command palette — document only what the app ships
- Responsive: usable at constrained window sizes; do not clip primary actions

## States & motion

- Interactive controls: default, hover/focus, pressed, disabled; surfaces that load or fail: loading, empty, error
- Motion: purposeful (presence, hierarchy, feedback); honour reduced-motion; 2–3 intentional motions for visually led work — none decorative

## Flutter coexistence

When the workspace is Flutter: keep Material 3 / catalog practices; do not import competing CSS framework kits unused. Shared semantic names may bind to `ThemeData` without renaming the Flutter catalog owner.
