# Design web/desktop — anti-patterns

On-demand pack reference (PKG-DS + UNI-002). Not always-on.

## Hard stops (unless captain written exception)

1. **Apple asset dump** — shipping Apple Design Resource files into kit or product repos  
2. **Framework soup** — multiple competing UI kits installed unused  
3. **Abandon M3 on Flutter** — replacing the preserved Material 3 path with an ad-hoc web kit on a Flutter surface  
4. **Token bypass** — one-off colours/typography in features  
5. **Detect-forced design** — treating empty/weak markers as licence to auto-apply this pack  
6. **Fake visual pass** — claiming `visually_verified` without on-disk evidence / non-static method  
7. **Decorative motion** — motion without purpose; ignoring reduced-motion  

Also honour universal anti-patterns in `docs/sdlc/ecc-reference/universal-engineering.md`.
