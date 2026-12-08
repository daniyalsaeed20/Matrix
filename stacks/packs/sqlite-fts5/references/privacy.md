# SQLite FTS5 — privacy AC

On-demand pack reference (PKG-FTS privacy). Not always-on. Load when the FTS corpus or searchable history is in scope.

## Must (privacy AC)

1. **Index scope:** document which tables/columns enter the FTS corpus and why each field is needed for search UX  
2. **No secrets/credentials:** never index passwords, API keys, tokens, private keys, or equivalent secrets into FTS  
3. **Retention/deletion with source rows:** when a source row is deleted or expires under retention policy, remove or rebuild the corresponding FTS rows in the same control plane  
4. **PII minimisation:** index the minimum PII required for search; prefer non-sensitive tokens (ids, titles) over free-text PII dumps when product goals allow  

## Evidence when claiming searchable history done

- ACTIVE_TASK or module notes list index scope + retention linkage  
- Tests or review notes confirm secrets are excluded from indexed columns  
- Delete/retention path covers FTS as well as source tables  

## Fail

- Searchable history shipped with unbounded PII corpus and no retention  
- Credentials discoverable via FTS MATCH  
- Orphan FTS rows after source deletion without a rebuild exception documented and tested  
