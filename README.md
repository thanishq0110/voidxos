# VoidX OS

> One OS. Every App. No Limits.

VoidX is a lightweight, privacy-first, Arch-based Linux operating system that runs **Windows, macOS, Linux, and Android** applications seamlessly in a single, beautiful desktop environment.

## Features

- 🪟 **Windows App Support** — Run `.exe` and `.msi` via integrated Wine/Proton
- 🍎 **macOS App Support** — Run macOS apps via Darling compatibility layer
- 🐧 **Linux Native** — Full native Linux app support (pacman, flatpak, AppImage)
- 🤖 **Android App Support** — Run `.apk` files via Waydroid container
- 🎨 **Custom Desktop Shell** — Dark, minimal Wayland compositor built in Rust
- 🛒 **Unified App Store** — One store for all platforms
- 🔒 **Privacy First** — Zero telemetry, no tracking
- ⚡ **Lightweight** — Runs on low-spec hardware
- 🎮 **GPU Optimized** — Vulkan-first graphics pipeline

## Architecture

```
┌─────────────────────────────────────────┐
│          VoidX Desktop Shell            │
├─────────────────────────────────────────┤
│  Wine/Proton │ Darling │ Waydroid       │
│  (Windows)   │ (macOS) │ (Android)      │
├─────────────────────────────────────────┤
│        Wayland Compositor (wlroots)     │
├─────────────────────────────────────────┤
│          Linux Kernel (Arch base)       │
└─────────────────────────────────────────┘
```

## Quick Start

```bash
# Build the ISO
make iso

# Or step by step
cd build/
sudo ./build-iso.sh
```

## Project Structure

```
voidxos/
├── build/          # ISO build scripts & archiso profile
├── config/         # System configuration files
├── installer/      # Installation wizard scripts
├── shell/          # VoidX desktop shell (Rust + wlroots)
├── compat/         # Compatibility layers (Wine, Waydroid, Darling)
├── store/          # Unified app store
├── branding/       # Logos, wallpapers, themes
└── docs/           # Documentation & roadmap
```

## Requirements (Build Machine)

- Arch Linux or Arch-based distro
- `archiso` package installed
- Root access for ISO building
- ~10GB free disk space

## License

Proprietary — All Rights Reserved. See [LICENSE](LICENSE).
