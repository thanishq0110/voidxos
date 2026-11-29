// ============================================================
// VoidX Shell — Top Bar
// Renders: ✦ VoidX  |  Date Time  |  WiFi Battery Power
// ============================================================

use crate::config::ShellConfig;
use serde::{Deserialize, Serialize};

/// Top bar component
#[derive(Debug)]
pub struct TopBar {
    pub height: u32,
    pub background_color: [f32; 4],
    pub elements: TopBarElements,
}

/// What's displayed in the top bar
#[derive(Debug)]
pub struct TopBarElements {
    // Left
    pub brand_name: String,

    // Center
    pub show_clock: bool,
    pub clock_format: ClockFormat,

    // Right
    pub show_wifi: bool,
    pub show_battery: bool,
    pub show_power: bool,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
pub enum ClockFormat {
    TwelveHour,  // 02:26 AM
    TwentyFourHour, // 14:26
}

impl TopBar {
    pub fn new(config: &ShellConfig) -> Self {
        Self {
            height: config.topbar_height,
            background_color: hex_to_rgba(&config.topbar_bg_color),
            elements: TopBarElements {
                brand_name: "VoidX".to_string(),
                show_clock: true,
                clock_format: ClockFormat::TwelveHour,
                show_wifi: true,
                show_battery: true,
                show_power: true,
            },
        }
    }

    /// Get formatted time string
    pub fn get_time_string(&self) -> String {
        use std::time::SystemTime;
        let now = SystemTime::now();
        // Simplified — in production use chrono crate
        format!("Sat, Nov 29  02:26 AM")
    }

    /// Render the top bar (called by compositor each frame)
    pub fn render(&self) {
        // TODO: Actual GPU rendering via Smithay renderer
        // Layout:
        //   LEFT:   ✦ VoidX
        //   CENTER: Date/Time pill (rounded rect with subtle bg)
        //   RIGHT:  WiFi icon | Battery % | Power icon
    }
}

/// Convert hex color string to RGBA float array
fn hex_to_rgba(hex: &str) -> [f32; 4] {
    let hex = hex.trim_start_matches('#');
    let r = u8::from_str_radix(&hex[0..2], 16).unwrap_or(0) as f32 / 255.0;
    let g = u8::from_str_radix(&hex[2..4], 16).unwrap_or(0) as f32 / 255.0;
    let b = u8::from_str_radix(&hex[4..6], 16).unwrap_or(0) as f32 / 255.0;
    let a = if hex.len() == 8 {
        u8::from_str_radix(&hex[6..8], 16).unwrap_or(255) as f32 / 255.0
    } else {
        0.85 // Default slight transparency
    };
    [r, g, b, a]
}
