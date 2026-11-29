// ============================================================
// VoidX Shell — Configuration
// Loads from ~/.config/voidx/shell.toml
// ============================================================

use serde::{Deserialize, Serialize};
use std::fs;
use std::path::PathBuf;

pub const CONFIG_PATH: &str = "~/.config/voidx/shell.toml";

/// Main shell configuration
#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct ShellConfig {
    // ---- General ----
    pub theme: String,

    // ---- Top Bar ----
    pub topbar_height: u32,
    pub topbar_bg_color: String,

    // ---- Dock ----
    pub dock_height: u32,
    pub dock_icon_size: u32,
    pub dock_corner_radius: u32,
    pub dock_bg_color: String,

    // ---- Wallpaper ----
    pub wallpaper_path: String,
    pub wallpaper_mode: WallpaperMode,

    // ---- Windows ----
    pub window_corner_radius: u32,
    pub window_shadow: bool,
    pub window_animations: bool,
    pub animation_speed_ms: u32,

    // ---- Compositor ----
    pub vsync: bool,
    pub blur_enabled: bool,
    pub blur_radius: u32,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
pub enum WallpaperMode {
    Fill,
    Fit,
    Stretch,
    Center,
    Tile,
}

impl Default for ShellConfig {
    fn default() -> Self {
        Self {
            theme: "dark".to_string(),

            topbar_height: 36,
            topbar_bg_color: "#0a0a0f".to_string(),

            dock_height: 56,
            dock_icon_size: 40,
            dock_corner_radius: 16,
            dock_bg_color: "#1a1a24d9".to_string(),

            wallpaper_path: "/usr/share/voidx/branding/wallpapers/default.png".to_string(),
            wallpaper_mode: WallpaperMode::Fill,

            window_corner_radius: 10,
            window_shadow: true,
            window_animations: true,
            animation_speed_ms: 200,

            vsync: true,
            blur_enabled: true,
            blur_radius: 20,
        }
    }
}

impl ShellConfig {
    /// Load config from file, or return default
    pub fn load() -> Result<Self, Box<dyn std::error::Error>> {
        let path = expand_tilde(CONFIG_PATH);

        if path.exists() {
            let content = fs::read_to_string(&path)?;
            let config: ShellConfig = toml::from_str(&content)?;
            Ok(config)
        } else {
            // Create default config file
            let config = Self::default();
            config.save()?;
            Ok(config)
        }
    }

    /// Save current config to file
    pub fn save(&self) -> Result<(), Box<dyn std::error::Error>> {
        let path = expand_tilde(CONFIG_PATH);

        if let Some(parent) = path.parent() {
            fs::create_dir_all(parent)?;
        }

        let content = toml::to_string_pretty(self)?;
        fs::write(&path, content)?;
        Ok(())
    }
}

/// Expand ~ to home directory
fn expand_tilde(path: &str) -> PathBuf {
    if path.starts_with('~') {
        if let Ok(home) = std::env::var("HOME") {
            return PathBuf::from(path.replacen('~', &home, 1));
        }
    }
    PathBuf::from(path)
}
