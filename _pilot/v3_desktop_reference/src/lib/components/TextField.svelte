<script lang="ts">
  let {
    label,
    value = $bindable(""),
    placeholder = "",
    disabled = false,
  }: {
    label: string;
    value?: string;
    placeholder?: string;
    disabled?: boolean;
  } = $props();
</script>

<label class="field">
  <span>{label}</span>
  <input type="text" bind:value {placeholder} {disabled} />
</label>

<style>
  .field {
    display: flex;
    flex-direction: column;
    gap: var(--space-1);
    font-size: var(--type-label);
    color: var(--color-fg-muted);
  }
  input {
    font: inherit;
    font-size: var(--type-body);
    color: var(--color-fg-primary);
    background: var(--color-bg-canvas);
    border: 1px solid var(--color-border);
    border-radius: var(--radius-sm);
    padding: var(--space-2) var(--space-3);
  }
  input:focus {
    outline: 2px solid color-mix(in srgb, var(--color-accent) 60%, transparent);
    outline-offset: 1px;
  }
</style>
