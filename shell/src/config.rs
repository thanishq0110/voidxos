// ============================================================
// VoidX Shell — Configuration
// ============================================================

use serde::{Deserialize, Serialize};
use std::{fs, path::PathBuf};

#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct ShellConfig {
    pub topbar_height: u32,
    pub topbar_bg: String,
    pub dock_height: u32,
    pub dock_icon_size: u32,
    pub wallpaper: String,
    pub accent_color: String,
}

impl Default for ShellConfig {
    fn default() -> Self {
        Self {
            topbar_height: 36,
            topbar_bg: "#0a0a0fdd".into(),
            dock_height: 56,
            dock_icon_size: 40,
            wallpaper: "/usr/share/voidx/branding/wallpapers/default.png".into(),
            accent_color: "#6c7bff".into(),
        }
    }
}

impl ShellConfig {
    pub fn load() -> Result<Self, Box<dyn std::error::Error>> {
        let path = config_path();
        if path.exists() {
            let s = fs::read_to_string(&path)?;
            Ok(toml::from_str(&s)?)
        } else {
            let cfg = Self::default();
            if let Some(p) = path.parent() { fs::create_dir_all(p)?; }
            fs::write(&path, toml::to_string_pretty(&cfg)?)?;
            Ok(cfg)
        }
    }
}

fn config_path() -> PathBuf {
    let home = std::env::var("HOME").unwrap_or_else(|_| "/root".into());
    PathBuf::from(home).join(".config/voidx/shell.toml")
}
