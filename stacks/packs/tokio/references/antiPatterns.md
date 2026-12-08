# Tokio — anti-patterns

On-demand pack reference (PKG-TK). Not always-on.

## Fail patterns

| Pattern | Why it fails |
|---------|----------------|
| Unbounded `spawn` storms | Exhausts memory/CPU; no backpressure |
| Unbounded channels as default queues | Silent memory growth under load |
| Blocking I/O / CPU on async workers | Starves the runtime |
| Fire-and-forget critical tasks | No shutdown/cancel ownership |
| Claiming cancel/shutdown without tests | False production bar |
| Silent pack enable via soft `composesWith` | Violates CMP-002 / DESIGN approval gate |

## Prefer instead

- Bounded concurrency + explicit supervision
- Cancel tokens + timeouts at I/O edges
- Documented mixed sync/async bridges
- Captain enable fingerprint before applying this pack's rules
