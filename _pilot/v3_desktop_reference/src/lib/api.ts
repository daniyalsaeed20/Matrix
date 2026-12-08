import { invoke } from "@tauri-apps/api/core";

export type TaskItem = {
  id: number;
  title: string;
  status: string;
  created_at: string;
};

export type Settings = {
  display_name: string;
  theme: string;
};

export type CapabilityReport = {
  platform: string;
  arch: string;
  tauri_capability_profile: string;
  permissions: string[];
};

export type ResourceSample = {
  elapsed_ms: number;
  note: string;
};

export type JobStatus = {
  running: boolean;
  cancelled: boolean;
  ticks: number;
};

const browserFallback = typeof window !== "undefined" && !("__TAURI_INTERNALS__" in window);

async function call<T>(cmd: string, args?: Record<string, unknown>): Promise<T> {
  if (browserFallback) {
    return mockInvoke<T>(cmd, args);
  }
  return invoke<T>(cmd, args);
}

/** Browser-only mocks so Vite preview can exercise UI without a Tauri shell. */
function mockInvoke<T>(cmd: string, args?: Record<string, unknown>): T {
  const storeKey = "v3-desktop-reference-mock";
  type Store = {
    tasks: TaskItem[];
    settings: Settings;
    history: { id: number; title: string }[];
    job: JobStatus;
  };
  const raw = sessionStorage.getItem(storeKey);
  const store: Store = raw
    ? (JSON.parse(raw) as Store)
    : {
        tasks: [],
        settings: { display_name: "Pilot", theme: "dark" },
        history: [],
        job: { running: false, cancelled: false, ticks: 0 },
      };
  const save = () => sessionStorage.setItem(storeKey, JSON.stringify(store));

  switch (cmd) {
    case "list_tasks":
      return store.tasks as T;
    case "add_task": {
      const title = String(args?.title ?? "").trim();
      if (!title) throw new Error("title required");
      const lower = title.toLowerCase();
      if (
        lower.includes("api_key") ||
        lower.includes("apikey") ||
        lower.includes("password") ||
        lower.includes("secret=") ||
        lower.startsWith("sk-") ||
        lower.includes("-----begin")
      ) {
        throw new Error("refusing to index secret-like title into history/FTS");
      }
      const item: TaskItem = {
        id: Date.now(),
        title,
        status: "open",
        created_at: new Date().toISOString(),
      };
      store.tasks = [item, ...store.tasks];
      store.history = [{ id: item.id, title: item.title }, ...store.history].slice(0, 50);
      save();
      return item as T;
    }
    case "get_settings":
      return store.settings as T;
    case "save_settings": {
      store.settings = {
        display_name: String(args?.display_name ?? store.settings.display_name),
        theme: String(args?.theme ?? store.settings.theme),
      };
      save();
      return store.settings as T;
    }
    case "search_history": {
      const q = String(args?.query ?? "").toLowerCase();
      return store.history.filter((h) => h.title.toLowerCase().includes(q)) as T;
    }
    case "detect_capabilities":
      return {
        platform: navigator.platform,
        arch: "browser-mock",
        tauri_capability_profile: "minimal-core-default",
        permissions: ["core:default"],
      } as T;
    case "measure_resources":
      return { elapsed_ms: 1, note: "browser-mock sample" } as T;
    case "start_job":
      store.job = { running: true, cancelled: false, ticks: 0 };
      save();
      return store.job as T;
    case "cancel_job":
      store.job = { ...store.job, running: false, cancelled: true };
      save();
      return store.job as T;
    case "job_status":
      return store.job as T;
    default:
      throw new Error(`Unknown command: ${cmd}`);
  }
}

export const listTasks = () => call<TaskItem[]>("list_tasks");
export const addTask = (title: string) => call<TaskItem>("add_task", { title });
export const getSettings = () => call<Settings>("get_settings");
export const saveSettings = (display_name: string, theme: string) =>
  call<Settings>("save_settings", { display_name, theme });
export const searchHistory = (query: string) =>
  call<{ id: number; title: string }[]>("search_history", { query });
export const detectCapabilities = () => call<CapabilityReport>("detect_capabilities");
export const measureResources = () => call<ResourceSample>("measure_resources");
export const startJob = () => call<JobStatus>("start_job");
export const cancelJob = () => call<JobStatus>("cancel_job");
export const jobStatus = () => call<JobStatus>("job_status");
