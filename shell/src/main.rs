// ============================================================
// VoidX Shell — Entry Point
// A minimal Wayland compositor and desktop shell
// ============================================================

mod compositor;
mod topbar;
mod dock;
mod config;

use tracing::{info, error};
use tracing_subscriber;

fn main() {
    // Initialize logging
    tracing_subscriber::fmt()
        .with_env_filter("voidx_shell=info")
        .init();

    info!("╔══════════════════════════════════════╗");
    info!("║         VoidX OS Shell v0.1          ║");
    info!("║    One OS. Every App. No Limits.     ║");
    info!("╚══════════════════════════════════════╝");

    // Load configuration
    let config = match config::ShellConfig::load() {
        Ok(cfg) => {
            info!("Configuration loaded from {}", config::CONFIG_PATH);
            cfg
        }
        Err(e) => {
            error!("Failed to load config: {}, using defaults", e);
            config::ShellConfig::default()
        }
    };

    // Start the compositor
    info!("Starting Wayland compositor...");
    if let Err(e) = compositor::run(config) {
        error!("Compositor exited with error: {}", e);
        std::process::exit(1);
    }
}
