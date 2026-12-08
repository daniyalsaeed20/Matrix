<script lang="ts">
  import { onMount } from "svelte";
  import Button from "./lib/components/Button.svelte";
  import TextField from "./lib/components/TextField.svelte";
  import TaskList from "./lib/components/TaskList.svelte";
  import {
    addTask,
    cancelJob,
    detectCapabilities,
    getSettings,
    jobStatus,
    listTasks,
    measureResources,
    saveSettings,
    searchHistory,
    startJob,
    type CapabilityReport,
    type JobStatus,
    type ResourceSample,
    type Settings,
    type TaskItem,
  } from "./lib/api";

  let view = $state<"dashboard" | "settings">("dashboard");
  let tasks = $state<TaskItem[]>([]);
  let loading = $state(true);
  let error = $state<string | null>(null);
  let newTitle = $state("");
  let settings = $state<Settings>({ display_name: "", theme: "dark" });
  let settingsMsg = $state("");
  let query = $state("");
  let historyHits = $state<{ id: number; title: string }[]>([]);
  let caps = $state<CapabilityReport | null>(null);
  let resources = $state<ResourceSample | null>(null);
  let job = $state<JobStatus>({ running: false, cancelled: false, ticks: 0 });

  async function refreshTasks() {
    loading = true;
    error = null;
    try {
      tasks = await listTasks();
    } catch (e) {
      error = e instanceof Error ? e.message : String(e);
    } finally {
      loading = false;
    }
  }

  async function onAdd() {
    error = null;
    try {
      await addTask(newTitle);
      newTitle = "";
      await refreshTasks();
      if (query) historyHits = await searchHistory(query);
    } catch (e) {
      error = e instanceof Error ? e.message : String(e);
    }
  }

  async function onSaveSettings() {
    settingsMsg = "";
    try {
      settings = await saveSettings(settings.display_name, settings.theme);
      settingsMsg = "Settings saved.";
    } catch (e) {
      settingsMsg = e instanceof Error ? e.message : String(e);
    }
  }

  async function onSearch() {
    historyHits = await searchHistory(query);
  }

  async function onStartJob() {
    job = await startJob();
  }

  async function onCancelJob() {
    job = await cancelJob();
  }

  onMount(() => {
    void (async () => {
      await refreshTasks();
      settings = await getSettings();
      caps = await detectCapabilities();
      resources = await measureResources();
      job = await jobStatus();
    })();
  });
</script>

<main>
  <header>
    <p class="brand">m4tr!x v3</p>
    <h1>Desktop reference</h1>
    <p>Disposable cross-stack pilot — not a product app.</p>
    <nav>
      <Button
        label="Dashboard"
        variant={view === "dashboard" ? "primary" : "secondary"}
        onclick={() => (view = "dashboard")}
      />
      <Button
        label="Settings"
        variant={view === "settings" ? "primary" : "secondary"}
        onclick={() => (view = "settings")}
      />
    </nav>
  </header>

  {#if view === "dashboard"}
    <section aria-labelledby="tasks-heading">
      <h2 id="tasks-heading">Task dashboard</h2>
      <div class="row">
        <TextField label="New task" bind:value={newTitle} placeholder="Ship PIL evidence" />
        <Button label="Add" onclick={onAdd} disabled={!newTitle.trim()} />
      </div>
      <TaskList {tasks} {loading} {error} />
    </section>

    <section aria-labelledby="search-heading">
      <h2 id="search-heading">History search (FTS / lexical)</h2>
      <div class="row">
        <TextField label="Query" bind:value={query} placeholder="lexical match" />
        <Button label="Search" onclick={onSearch} />
      </div>
      {#if historyHits.length === 0}
        <p class="muted">No hits.</p>
      {:else}
        <ul class="hits">
          {#each historyHits as hit (hit.id)}
            <li>{hit.title}</li>
          {/each}
        </ul>
      {/if}
    </section>

    <section aria-labelledby="job-heading">
      <h2 id="job-heading">Background job</h2>
      <p class="muted">
        running={String(job.running)} cancelled={String(job.cancelled)} ticks={job.ticks}
      </p>
      <div class="row">
        <Button label="Start" onclick={onStartJob} disabled={job.running} />
        <Button label="Cancel" variant="destructive" onclick={onCancelJob} disabled={!job.running} />
      </div>
    </section>

    <section aria-labelledby="caps-heading">
      <h2 id="caps-heading">Capability detection</h2>
      {#if caps}
        <pre>{JSON.stringify(caps, null, 2)}</pre>
      {:else}
        <p class="muted">Loading…</p>
      {/if}
      {#if resources}
        <p class="muted">Resource sample: {resources.elapsed_ms} ms — {resources.note}</p>
      {/if}
    </section>
  {:else}
    <section aria-labelledby="settings-heading">
      <h2 id="settings-heading">Settings</h2>
      <div class="stack">
        <TextField label="Display name" bind:value={settings.display_name} />
        <TextField label="Theme" bind:value={settings.theme} />
        <Button label="Save" onclick={onSaveSettings} />
        {#if settingsMsg}
          <p class="muted" role="status">{settingsMsg}</p>
        {/if}
      </div>
    </section>
  {/if}
</main>

<style>
  main {
    max-width: 52rem;
    margin: 0 auto;
    padding: var(--space-8) var(--space-6);
    display: flex;
    flex-direction: column;
    gap: var(--space-8);
  }
  header nav {
    display: flex;
    gap: var(--space-2);
    margin-top: var(--space-4);
  }
  .brand {
    margin: 0;
    font-size: var(--type-label);
    letter-spacing: 0.12em;
    text-transform: uppercase;
    color: var(--color-accent);
    animation: brand-in var(--motion-normal) ease-out;
  }
  .row {
    display: flex;
    flex-wrap: wrap;
    align-items: flex-end;
    gap: var(--space-3);
    margin-bottom: var(--space-4);
  }
  .stack {
    display: flex;
    flex-direction: column;
    gap: var(--space-3);
    max-width: 24rem;
  }
  .muted {
    color: var(--color-fg-muted);
  }
  .hits {
    margin: 0;
    padding-left: var(--space-6);
  }
  pre {
    margin: 0;
    padding: var(--space-4);
    overflow: auto;
    background: var(--color-bg-surface);
    border: 1px solid var(--color-border);
    border-radius: var(--radius-md);
    font-family: var(--type-mono);
    font-size: var(--type-label);
  }
  @keyframes brand-in {
    from {
      opacity: 0;
      letter-spacing: 0.2em;
    }
    to {
      opacity: 1;
      letter-spacing: 0.12em;
    }
  }
</style>
