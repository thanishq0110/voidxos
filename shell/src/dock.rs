// ============================================================
// VoidX Shell — Dock
// Floating bottom dock with pinned application icons
// ============================================================

use crate::config::ShellConfig;
use serde::{Deserialize, Serialize};

/// Dock component — floating bar at bottom center
#[derive(Debug)]
pub struct Dock {
    pub height: u32,
    pub icon_size: u32,
    pub corner_radius: u32,
    pub background_color: [f32; 4],
    pub position: DockPosition,
    pub pinned_apps: Vec<DockApp>,
    pub running_apps: Vec<DockApp>,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
pub enum DockPosition {
    Bottom,
    Top,
    Left,
    Right,
}

/// A single app entry in the dock
#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct DockApp {
    pub name: String,
    pub icon: String,       // Path to icon or icon name
    pub exec: String,       // Command to launch
    pub platform: AppPlatform,
    pub is_running: bool,
}

/// Which platform/compat layer this app runs on
#[derive(Debug, Clone, Serialize, Deserialize)]
pub enum AppPlatform {
    Native,     // Linux native
    Wine,       // Windows app via Wine
    Waydroid,   // Android app via Waydroid
    Darling,    // macOS app via Darling
    Flatpak,    // Flatpak sandboxed app
}

impl Dock {
    pub fn new(config: &ShellConfig) -> Self {
        Self {
            height: config.dock_height,
            icon_size: config.dock_icon_size,
            corner_radius: config.dock_corner_radius,
            background_color: [0.1, 0.1, 0.12, 0.85],
            position: DockPosition::Bottom,
            pinned_apps: Self::default_pinned_apps(),
            running_apps: Vec::new(),
        }
    }

    /// Default pinned apps for a fresh install
    fn default_pinned_apps() -> Vec<DockApp> {
        vec![
            DockApp {
                name: "App Grid".into(),
                icon: "view-app-grid-symbolic".into(),
                exec: "voidx-launcher".into(),
                platform: AppPlatform::Native,
                is_running: false,
            },
            DockApp {
                name: "Files".into(),
                icon: "system-file-manager".into(),
                exec: "thunar".into(),
                platform: AppPlatform::Native,
                is_running: false,
            },
            DockApp {
                name: "Browser".into(),
                icon: "firefox".into(),
                exec: "firefox".into(),
                platform: AppPlatform::Native,
                is_running: false,
            },
            DockApp {
                name: "Terminal".into(),
                icon: "utilities-terminal".into(),
                exec: "alacritty".into(),
                platform: AppPlatform::Native,
                is_running: false,
            },
            DockApp {
                name: "Settings".into(),
                icon: "preferences-system".into(),
                exec: "voidx-settings".into(),
                platform: AppPlatform::Native,
                is_running: false,
            },
        ]
    }

    /// Add a running app indicator to the dock
    pub fn app_launched(&mut self, app: DockApp) {
        // Check if already pinned
        for pinned in &mut self.pinned_apps {
            if pinned.exec == app.exec {
                pinned.is_running = true;
                return;
            }
        }
        // Not pinned — add to running apps
        self.running_apps.push(app);
    }

    /// Render the dock (called by compositor each frame)
    pub fn render(&self) {
        // TODO: Actual GPU rendering
        // Layout:
        //   - Floating rounded rectangle, centered at bottom
        //   - Horizontal row of icons with padding
        //   - Running apps show a small dot indicator below icon
        //   - Hover: icon scales up slightly (1.2x)
        //   - Background: semi-transparent dark with blur
    }
}
