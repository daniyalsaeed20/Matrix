# Stack fixtures

## Registry validate (T02)

| Fixture | Expect |
|---------|--------|
| Live `stacks/registry.json` | PASS |
| `valid-empty-fixtures` | PASS (`fixtures: []` allowed — STK-001) |
| `invalid-missing-required` | BLOCK (empty `references`) |
| `invalid-kind` | BLOCK (`kind` not in STK-002 enum) |
| `invalid-missing-file` | BLOCK (rules path missing) |

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File stacks/fixtures/Invoke-StackRegistryFixtureTests.ps1
```

## Composition (T04)

| Suite | Expect |
|-------|--------|
| `compose/Invoke-ComposeFixtureTests.ps1` | CMP-004 ±, approval gate ±, flutter+functions, facade rule basenames |
| `Invoke-FacadeNondivergenceTests.ps1` | MANIFEST facade ↔ pack rules/agents basenames; constitution hash twins |

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File stacks/fixtures/compose/Invoke-ComposeFixtureTests.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File stacks/fixtures/Invoke-FacadeNondivergenceTests.ps1
```

Schemas resolve from kit `stacks/schema` when a fixture tree has no local `schema/`.
