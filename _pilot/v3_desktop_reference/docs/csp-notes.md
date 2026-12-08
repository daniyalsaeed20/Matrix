# CSP notes — v3 desktop reference

CSP in `src-tauri/tauri.conf.json`:

```
default-src 'self'; script-src 'self'; style-src 'self' 'unsafe-inline'; img-src 'self' data:; connect-src 'self' ipc: http://ipc.localhost
```

**Allowlist exception:** `style-src 'unsafe-inline'` is required for Svelte scoped component CSS injected as style tags in the webview. Scripts remain `'self'` only. No remote script hosts.
