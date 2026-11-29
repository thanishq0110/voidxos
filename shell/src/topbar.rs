// ============================================================
// VoidX Shell — Top Bar
// ============================================================

use gtk4::prelude::*;
use gtk4::{Application, ApplicationWindow, Box, Label, Orientation, Align};
use gtk4_layer_shell::{Layer, Edge, LayerShell};
use chrono::Local;
use crate::config::ShellConfig;

pub fn build(app: &Application, config: &ShellConfig) {
    let window = ApplicationWindow::builder()
        .application(app)
        .default_width(1920)
        .default_height(config.topbar_height as i32)
        .build();

    // Make it a Wayland layer surface (stays on top of all windows)
    window.init_layer_shell();
    window.set_layer(Layer::Top);
    window.set_anchor(Edge::Top, true);
    window.set_anchor(Edge::Left, true);
    window.set_anchor(Edge::Right, true);
    window.set_exclusive_zone(config.topbar_height as i32);

    // ---- Layout ----
    let bar = Box::new(Orientation::Horizontal, 0);
    bar.add_css_class("topbar");

    // LEFT: VoidX branding
    let brand = Label::new(Some("✦ VoidX"));
    brand.add_css_class("topbar-brand");
    brand.set_halign(Align::Start);
    bar.append(&brand);

    // CENTER: Date + Time pill
    let spacer_left = Box::new(Orientation::Horizontal, 0);
    spacer_left.set_hexpand(true);
    bar.append(&spacer_left);

    let clock_label = Label::new(None);
    clock_label.add_css_class("topbar-clock");
    update_clock(&clock_label);
    bar.append(&clock_label);

    // Auto-update clock every second
    let clock_clone = clock_label.clone();
    glib::timeout_add_seconds_local(1, move || {
        update_clock(&clock_clone);
        glib::ControlFlow::Continue
    });

    // RIGHT: system tray (WiFi, Battery, Power)
    let spacer_right = Box::new(Orientation::Horizontal, 0);
    spacer_right.set_hexpand(true);
    bar.append(&spacer_right);

    let tray = Box::new(Orientation::Horizontal, 8);
    tray.add_css_class("topbar-tray");
    tray.set_halign(Align::End);

    let wifi = Label::new(Some(""));
    wifi.add_css_class("topbar-icon");
    tray.append(&wifi);

    let battery = Label::new(Some("🔋"));
    battery.add_css_class("topbar-icon");
    tray.append(&battery);

    let power = Label::new(Some("⏻"));
    power.add_css_class("topbar-icon");
    tray.append(&power);

    bar.append(&tray);

    window.set_child(Some(&bar));
    window.present();
}

fn update_clock(label: &Label) {
    let now = Local::now();
    let time_str = now.format("%a, %b %d  %I:%M %p").to_string();
    label.set_label(&time_str);
}
