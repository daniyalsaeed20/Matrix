use parking_lot::Mutex;
use serde::{Deserialize, Serialize};
use std::sync::atomic::{AtomicBool, Ordering};
use std::sync::Arc;
use tokio::task::JoinHandle;
use tokio::time::{sleep, Duration};

#[derive(Debug, Clone, Serialize, Deserialize, PartialEq, Eq)]
pub struct JobStatus {
    pub running: bool,
    pub cancelled: bool,
    pub ticks: u32,
}

#[derive(Default)]
struct JobInner {
    running: bool,
    cancelled: bool,
    ticks: u32,
}

/// Bounded background job with cooperative cancel + graceful shutdown.
pub struct JobManager {
    inner: Arc<Mutex<JobInner>>,
    cancel: Arc<AtomicBool>,
    handle: Mutex<Option<JoinHandle<()>>>,
}

impl JobManager {
    pub fn new() -> Self {
        Self {
            inner: Arc::new(Mutex::new(JobInner::default())),
            cancel: Arc::new(AtomicBool::new(false)),
            handle: Mutex::new(None),
        }
    }

    pub fn status(&self) -> JobStatus {
        let g = self.inner.lock();
        JobStatus {
            running: g.running,
            cancelled: g.cancelled,
            ticks: g.ticks,
        }
    }

    pub fn start(&self) -> JobStatus {
        {
            let mut g = self.inner.lock();
            if g.running {
                return JobStatus {
                    running: true,
                    cancelled: g.cancelled,
                    ticks: g.ticks,
                };
            }
            g.running = true;
            g.cancelled = false;
            g.ticks = 0;
        }
        self.cancel.store(false, Ordering::SeqCst);

        let inner = Arc::clone(&self.inner);
        let cancel = Arc::clone(&self.cancel);
        let handle = tokio::spawn(async move {
            // Bound: max 20 ticks (~2s) then auto-complete.
            for _ in 0..20 {
                if cancel.load(Ordering::SeqCst) {
                    let mut g = inner.lock();
                    g.running = false;
                    g.cancelled = true;
                    return;
                }
                sleep(Duration::from_millis(100)).await;
                let mut g = inner.lock();
                g.ticks = g.ticks.saturating_add(1);
            }
            let mut g = inner.lock();
            g.running = false;
        });

        *self.handle.lock() = Some(handle);
        self.status()
    }

    pub fn cancel(&self) -> JobStatus {
        self.cancel.store(true, Ordering::SeqCst);
        if let Some(handle) = self.handle.lock().take() {
            handle.abort();
        }
        let mut g = self.inner.lock();
        if g.running || g.ticks > 0 {
            g.cancelled = true;
        }
        g.running = false;
        JobStatus {
            running: g.running,
            cancelled: g.cancelled,
            ticks: g.ticks,
        }
    }

    /// Graceful shutdown for app exit: signal cancel and drop handle.
    pub async fn shutdown(&self) {
        self.cancel.store(true, Ordering::SeqCst);
        let handle = self.handle.lock().take();
        if let Some(h) = handle {
            h.abort();
            let _ = h.await;
        }
        let mut g = self.inner.lock();
        g.running = false;
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[tokio::test]
    async fn cancel_stops_job() {
        let mgr = JobManager::new();
        let started = mgr.start();
        assert!(started.running);
        sleep(Duration::from_millis(150)).await;
        let cancelled = mgr.cancel();
        assert!(!cancelled.running);
        assert!(cancelled.cancelled);
        assert!(cancelled.ticks >= 1);
    }

    #[tokio::test]
    async fn shutdown_is_idempotent() {
        let mgr = JobManager::new();
        mgr.start();
        mgr.shutdown().await;
        mgr.shutdown().await;
        assert!(!mgr.status().running);
    }
}
