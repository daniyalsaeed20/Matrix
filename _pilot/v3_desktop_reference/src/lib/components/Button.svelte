<script lang="ts">
  type Variant = "primary" | "secondary" | "destructive";

  let {
    label,
    variant = "primary",
    disabled = false,
    onclick,
  }: {
    label: string;
    variant?: Variant;
    disabled?: boolean;
    onclick?: (e: MouseEvent) => void;
  } = $props();
</script>

<button class="btn {variant}" type="button" {disabled} {onclick}>{label}</button>

<style>
  .btn {
    font: inherit;
    font-size: var(--type-label);
    padding: var(--space-2) var(--space-4);
    border-radius: var(--radius-sm);
    border: 1px solid var(--color-border);
    cursor: pointer;
    transition: background var(--motion-fast), opacity var(--motion-fast);
  }
  .btn:disabled {
    opacity: 0.45;
    cursor: not-allowed;
  }
  .primary {
    background: var(--color-accent);
    color: var(--color-fg-on-accent);
    border-color: transparent;
  }
  .secondary {
    background: transparent;
    color: var(--color-fg-primary);
  }
  .destructive {
    background: transparent;
    color: var(--color-danger);
    border-color: var(--color-danger);
  }
</style>
