// ============================================================
// VoidX Shell — Dock
// ============================================================

use gtk4::prelude::*;
use gtk4::{Application, ApplicationWindow, Box, Button, Label, Orientation};
use gtk4_layer_shell::{Layer, Edge, LayerShell};
use crate::config::ShellConfig;

pub fn build(app: &Application, config: &ShellConfig) {
    let window = ApplicationWindow::builder()
        .application(app)
        .build();

    // Wayland layer surface — floating bottom dock
    window.init_layer_shell();
    window.set_layer(Layer::Top);
    window.set_anchor(Edge::Bottom, true);
    window.set_margin(Edge::Bottom, 8);
    window.set_exclusive_zone(-1); // Don't reserve space — float over content

    let dock = Box::new(Orientation::Horizontal, 8);
    dock.add_css_class("dock");

    // Add pinned apps
    for (icon, name, cmd) in default_apps() {
        let btn = make_dock_button(icon, name, cmd);
        dock.append(&btn);
    }

    window.set_child(Some(&dock));
    window.present();
}

fn make_dock_button(icon: &str, name: &str, cmd: &str) -> Button {
    let vbox = Box::new(Orientation::Vertical, 2);

    let icon_label = Label::new(Some(icon));
    icon_label.add_css_class("dock-icon");

    vbox.append(&icon_label);

    let btn = Button::builder()
        .child(&vbox)
        .tooltip_text(name)
        .build();
    btn.add_css_class("dock-btn");

    let cmd = cmd.to_string();
    btn.connect_clicked(move |_| {
        let _ = std::process::Command::new("sh")
            .arg("-c")
            .arg(&cmd)
            .spawn();
    });

    btn
}

fn default_apps() -> Vec<(&'static str, &'static str, &'static str)> {
    vec![
        ("⊞", "App Grid", "voidx-launcher"),
        ("📁", "Files", "thunar"),
        ("🌐", "Browser", "firefox"),
        ("💬", "Discord", "discord"),
        ("🎵", "Spotify", "spotify"),
        ("⚙", "Settings", "voidx-settings"),
    ]
}
