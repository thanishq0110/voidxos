// ============================================================
// VoidX Shell — Entry Point
// ============================================================

mod topbar;
mod dock;
mod config;

use gtk4::prelude::*;
use gtk4::Application;
use tracing::info;

const APP_ID: &str = "com.voidxos.shell";

fn main() {
    // Initialize logging
    tracing_subscriber::fmt()
        .with_env_filter("voidx_shell=info")
        .init();

    info!("Starting VoidX Shell v0.1.0");

    // Load config
    let config = config::ShellConfig::load().unwrap_or_default();

    // Create GTK application
    let app = Application::builder()
        .application_id(APP_ID)
        .build();

    app.connect_activate(move |app| {
        // Apply dark theme
        let display = gtk4::gdk::Display::default().expect("No display found");
        gtk4::StyleContext::add_provider_for_display(
            &display,
            &load_css(),
            gtk4::STYLE_PROVIDER_PRIORITY_APPLICATION,
        );

        // Launch top bar
        topbar::build(&app, &config);

        // Launch dock
        dock::build(&app, &config);

        info!("VoidX Shell UI launched");
    });

    app.run();
}

fn load_css() -> gtk4::CssProvider {
    let provider = gtk4::CssProvider::new();
    provider.load_from_string(include_str!("../assets/style.css"));
    provider
}
