mod db;
mod jobs;

use db::{HistoryHit, Settings, Store, TaskItem};
use jobs::{JobManager, JobStatus};
use parking_lot::Mutex;
use serde::Serialize;
use std::path::PathBuf;
use std::sync::Arc;
use std::time::Instant;
use tauri::{Manager, State};

pub struct AppState {
    pub store: Mutex<Store>,
    pub jobs: JobManager,
}

#[derive(Debug, Serialize)]
pub struct CapabilityReport {
    pub platform: String,
    pub arch: String,
    pub tauri_capability_profile: String,
    pub permissions: Vec<String>,
}

#[derive(Debug, Serialize)]
pub struct ResourceSample {
    pub elapsed_ms: u128,
    pub note: String,
}

#[tauri::command]
fn list_tasks(state: State<'_, Arc<AppState>>) -> Result<Vec<TaskItem>, String> {
    state.store.lock().list_tasks().map_err(|e| e.to_string())
}

#[tauri::command]
fn add_task(state: State<'_, Arc<AppState>>, title: String) -> Result<TaskItem, String> {
    state
        .store
        .lock()
        .add_task(&title)
        .map_err(|e| e.to_string())
}

#[tauri::command]
fn get_settings(state: State<'_, Arc<AppState>>) -> Result<Settings, String> {
    state.store.lock().get_settings().map_err(|e| e.to_string())
}

#[tauri::command]
fn save_settings(
    state: State<'_, Arc<AppState>>,
    display_name: String,
    theme: String,
) -> Result<Settings, String> {
    state
        .store
        .lock()
        .save_settings(&display_name, &theme)
        .map_err(|e| e.to_string())
}

#[tauri::command]
fn search_history(
    state: State<'_, Arc<AppState>>,
    query: String,
) -> Result<Vec<HistoryHit>, String> {
    state
        .store
        .lock()
        .search_history(&query)
        .map_err(|e| e.to_string())
}

#[tauri::command]
fn detect_capabilities() -> CapabilityReport {
    CapabilityReport {
        platform: std::env::consts::OS.to_string(),
        arch: std::env::consts::ARCH.to_string(),
        tauri_capability_profile: "minimal-core-default".into(),
        permissions: vec!["core:default".into()],
    }
}

#[tauri::command]
fn measure_resources() -> ResourceSample {
    let start = Instant::now();
    // Lightweight sample hook — no elevated APIs.
    let _ = std::thread::available_parallelism();
    ResourceSample {
        elapsed_ms: start.elapsed().as_millis(),
        note: "cpu_parallelism_probe".into(),
    }
}

#[tauri::command]
fn start_job(state: State<'_, Arc<AppState>>) -> JobStatus {
    state.jobs.start()
}

#[tauri::command]
fn cancel_job(state: State<'_, Arc<AppState>>) -> JobStatus {
    state.jobs.cancel()
}

#[tauri::command]
fn job_status(state: State<'_, Arc<AppState>>) -> JobStatus {
    state.jobs.status()
}

fn db_path(app: &tauri::AppHandle) -> PathBuf {
    app.path()
        .app_data_dir()
        .unwrap_or_else(|_| PathBuf::from("."))
        .join("pilot.sqlite")
}

#[cfg_attr(mobile, tauri::mobile_entry_point)]
pub fn run() {
    tauri::Builder::default()
        .setup(|app| {
            let path = db_path(app.handle());
            let store = Store::open(&path).map_err(|e| e.to_string())?;
            let state = Arc::new(AppState {
                store: Mutex::new(store),
                jobs: JobManager::new(),
            });
            app.manage(state);
            Ok(())
        })
        .invoke_handler(tauri::generate_handler![
            list_tasks,
            add_task,
            get_settings,
            save_settings,
            search_history,
            detect_capabilities,
            measure_resources,
            start_job,
            cancel_job,
            job_status
        ])
        .run(tauri::generate_context!())
        .expect("error while running tauri application");
}

#[cfg(test)]
mod ipc_boundary_tests {
    use super::db::Store;

    #[test]
    fn invalid_empty_title_rejected() {
        let store = Store::open_in_memory().unwrap();
        assert!(store.add_task("   ").is_err());
    }

    #[test]
    fn happy_add_list() {
        let store = Store::open_in_memory().unwrap();
        store.add_task("ok").unwrap();
        assert_eq!(store.list_tasks().unwrap().len(), 1);
    }
}
