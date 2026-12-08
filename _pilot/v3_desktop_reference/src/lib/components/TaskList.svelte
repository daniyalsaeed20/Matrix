<script lang="ts">
  import type { TaskItem } from "../api";

  let {
    tasks,
    loading = false,
    error = null,
  }: {
    tasks: TaskItem[];
    loading?: boolean;
    error?: string | null;
  } = $props();
</script>

{#if loading}
  <p class="state" role="status">Loading tasks…</p>
{:else if error}
  <p class="state error" role="alert">{error}</p>
{:else if tasks.length === 0}
  <p class="state" role="status">No tasks yet. Add one to prove persistence.</p>
{:else}
  <ul>
    {#each tasks as task (task.id)}
      <li>
        <span class="title">{task.title}</span>
        <span class="meta">{task.status}</span>
      </li>
    {/each}
  </ul>
{/if}

<style>
  ul {
    list-style: none;
    margin: 0;
    padding: 0;
    display: flex;
    flex-direction: column;
    gap: var(--space-2);
  }
  li {
    display: flex;
    justify-content: space-between;
    gap: var(--space-4);
    padding: var(--space-3) var(--space-4);
    background: var(--color-bg-surface);
    border: 1px solid var(--color-border);
    border-radius: var(--radius-md);
    animation: enter var(--motion-normal) ease-out;
  }
  .title {
    color: var(--color-fg-primary);
  }
  .meta {
    color: var(--color-fg-muted);
    font-size: var(--type-label);
    font-family: var(--type-mono);
  }
  .state {
    margin: 0;
    padding: var(--space-4);
    border: 1px dashed var(--color-border);
    border-radius: var(--radius-md);
  }
  .error {
    color: var(--color-danger);
    border-color: color-mix(in srgb, var(--color-danger) 40%, var(--color-border));
  }
  @keyframes enter {
    from {
      opacity: 0;
      transform: translateY(4px);
    }
    to {
      opacity: 1;
      transform: translateY(0);
    }
  }
</style>
