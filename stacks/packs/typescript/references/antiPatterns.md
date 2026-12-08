# TypeScript — anti-patterns

On-demand pack reference (PKG-TS + UNI-002). Not always-on.

## Hard stops (unless captain written exception)

1. **`any` sprawl** — widespread `any` / unchecked assertions to “finish faster”
2. **Types-as-trust** — treating compile success as validation of external input
3. **TS⇒Node conflation** — forcing Node service architecture on pure frontend TS (violates CMP-004)
4. **Silent async failure** — empty `catch`, ignored promises, swallowed rejections at boundaries
5. **Speculative type layers** — unused generic frameworks / mapper stacks with no current consumer (UNI-002)

Also honour universal anti-patterns in `docs/sdlc/ecc-reference/universal-engineering.md`.
