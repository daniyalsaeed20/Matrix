use rusqlite::{params, Connection, OptionalExtension};
use serde::{Deserialize, Serialize};
use std::path::Path;
use thiserror::Error;

#[derive(Debug, Error)]
pub enum DbError {
    #[error("sqlite: {0}")]
    Sqlite(#[from] rusqlite::Error),
    #[error("io: {0}")]
    Io(#[from] std::io::Error),
    #[error("validation: {0}")]
    Validation(String),
}

#[derive(Debug, Clone, Serialize, Deserialize, PartialEq, Eq)]
pub struct TaskItem {
    pub id: i64,
    pub title: String,
    pub status: String,
    pub created_at: String,
}

#[derive(Debug, Clone, Serialize, Deserialize, PartialEq, Eq)]
pub struct Settings {
    pub display_name: String,
    pub theme: String,
}

#[derive(Debug, Clone, Serialize, Deserialize, PartialEq, Eq)]
pub struct HistoryHit {
    pub id: i64,
    pub title: String,
}

const MIGRATION_SQL: &str = include_str!("../migrations/001_init.sql");

pub struct Store {
    conn: Connection,
}

impl Store {
    pub fn open(path: &Path) -> Result<Self, DbError> {
        if let Some(parent) = path.parent() {
            std::fs::create_dir_all(parent)?;
        }
        let conn = Connection::open(path)?;
        conn.execute_batch(MIGRATION_SQL)?;
        let store = Self { conn };
        store.ensure_default_settings()?;
        Ok(store)
    }

    pub fn open_in_memory() -> Result<Self, DbError> {
        let conn = Connection::open_in_memory()?;
        conn.execute_batch(MIGRATION_SQL)?;
        let store = Self { conn };
        store.ensure_default_settings()?;
        Ok(store)
    }

    fn ensure_default_settings(&self) -> Result<(), DbError> {
        self.conn.execute(
            "INSERT OR IGNORE INTO settings(key, value) VALUES ('display_name', 'Pilot')",
            [],
        )?;
        self.conn.execute(
            "INSERT OR IGNORE INTO settings(key, value) VALUES ('theme', 'dark')",
            [],
        )?;
        Ok(())
    }

    pub fn list_tasks(&self) -> Result<Vec<TaskItem>, DbError> {
        let mut stmt = self
            .conn
            .prepare("SELECT id, title, status, created_at FROM tasks ORDER BY id DESC")?;
        let rows = stmt.query_map([], |row| {
            Ok(TaskItem {
                id: row.get(0)?,
                title: row.get(1)?,
                status: row.get(2)?,
                created_at: row.get(3)?,
            })
        })?;
        let mut out = Vec::new();
        for r in rows {
            out.push(r?);
        }
        Ok(out)
    }

    pub fn add_task(&self, title: &str) -> Result<TaskItem, DbError> {
        let title = title.trim();
        if title.is_empty() {
            return Err(DbError::Validation("title required".into()));
        }
        // Privacy: never accept secret-looking values into FTS corpus.
        if looks_like_secret(title) {
            return Err(DbError::Validation(
                "refusing to index secret-like title into history/FTS".into(),
            ));
        }
        let created_at = chrono_like_now();
        self.conn.execute(
            "INSERT INTO tasks(title, status, created_at) VALUES (?1, 'open', ?2)",
            params![title, created_at],
        )?;
        let id = self.conn.last_insert_rowid();
        self.conn.execute(
            "INSERT INTO history(task_id, title, created_at) VALUES (?1, ?2, ?3)",
            params![id, title, created_at],
        )?;
        Ok(TaskItem {
            id,
            title: title.to_string(),
            status: "open".into(),
            created_at,
        })
    }

    pub fn get_settings(&self) -> Result<Settings, DbError> {
        Ok(Settings {
            display_name: self
                .get_setting("display_name")?
                .unwrap_or_else(|| "Pilot".into()),
            theme: self.get_setting("theme")?.unwrap_or_else(|| "dark".into()),
        })
    }

    pub fn save_settings(&self, display_name: &str, theme: &str) -> Result<Settings, DbError> {
        self.set_setting("display_name", display_name.trim())?;
        self.set_setting("theme", theme.trim())?;
        self.get_settings()
    }

    fn get_setting(&self, key: &str) -> Result<Option<String>, DbError> {
        let mut stmt = self
            .conn
            .prepare("SELECT value FROM settings WHERE key = ?1")?;
        let v = stmt
            .query_row(params![key], |row| row.get::<_, String>(0))
            .optional()?;
        Ok(v)
    }

    fn set_setting(&self, key: &str, value: &str) -> Result<(), DbError> {
        self.conn.execute(
            "INSERT INTO settings(key, value) VALUES (?1, ?2)
             ON CONFLICT(key) DO UPDATE SET value = excluded.value",
            params![key, value],
        )?;
        Ok(())
    }

    /// Lexical FTS5 MATCH (not semantic).
    pub fn search_history(&self, query: &str) -> Result<Vec<HistoryHit>, DbError> {
        let q = query.trim();
        if q.is_empty() {
            return Ok(vec![]);
        }
        // Escape FTS5 special chars roughly by quoting as a phrase when needed.
        let safe = q.replace('"', " ");
        let mut stmt = self.conn.prepare(
            "SELECT h.id, h.title
             FROM history_fts f
             JOIN history h ON h.id = f.rowid
             WHERE history_fts MATCH ?1
             ORDER BY rank
             LIMIT 50",
        )?;
        let rows = stmt.query_map(params![safe], |row| {
            Ok(HistoryHit {
                id: row.get(0)?,
                title: row.get(1)?,
            })
        })?;
        let mut out = Vec::new();
        for r in rows {
            out.push(r?);
        }
        Ok(out)
    }

    pub fn delete_task(&self, id: i64) -> Result<(), DbError> {
        self.conn
            .execute("DELETE FROM tasks WHERE id = ?1", params![id])?;
        Ok(())
    }
}

fn looks_like_secret(title: &str) -> bool {
    let lower = title.to_ascii_lowercase();
    lower.contains("api_key")
        || lower.contains("apikey")
        || lower.contains("password")
        || lower.contains("secret=")
        || lower.starts_with("sk-")
        || lower.contains("-----begin")
}

fn chrono_like_now() -> String {
    // Avoid chrono crate dep; ISO-ish UTC from system time is enough for pilot.
    use std::time::{SystemTime, UNIX_EPOCH};
    let secs = SystemTime::now()
        .duration_since(UNIX_EPOCH)
        .map(|d| d.as_secs())
        .unwrap_or(0);
    format!("{secs}")
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn settings_round_trip() {
        let store = Store::open_in_memory().unwrap();
        let s = store.save_settings("Captain", "dark").unwrap();
        assert_eq!(s.display_name, "Captain");
        assert_eq!(store.get_settings().unwrap().display_name, "Captain");
    }

    #[test]
    fn task_persist_and_fts_lexical() {
        let store = Store::open_in_memory().unwrap();
        store.add_task("Ship PIL evidence").unwrap();
        store.add_task("Other note").unwrap();
        let hits = store.search_history("PIL").unwrap();
        assert_eq!(hits.len(), 1);
        assert!(hits[0].title.contains("PIL"));
    }

    #[test]
    fn refuse_secret_like_title() {
        let store = Store::open_in_memory().unwrap();
        let err = store.add_task("password=hunter2").unwrap_err();
        assert!(matches!(err, DbError::Validation(_)));
    }

    #[test]
    fn delete_task_removes_history_via_cascade() {
        let store = Store::open_in_memory().unwrap();
        let t = store.add_task("temporary").unwrap();
        store.delete_task(t.id).unwrap();
        let hits = store.search_history("temporary").unwrap();
        assert!(hits.is_empty());
    }
}
