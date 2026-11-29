# VoidX OS — System Architecture

## Overview

VoidX OS is a custom Linux distribution built on Arch Linux that provides
seamless cross-platform application compatibility through integrated
translation layers, all wrapped in a custom Wayland desktop shell.

## Architecture Diagram

```
┌─────────────────────────────────────────────────────────────────┐
│                     VoidX Desktop Shell                         │
│   ┌──────────┐  ┌──────────────────────────┐  ┌────────────┐   │
│   │ Top Bar  │  │  Window Manager          │  │   Dock     │   │
│   │          │  │  (tiling + floating)      │  │  (floating)│   │
│   └──────────┘  └──────────────────────────┘  └────────────┘   │
├─────────────────────────────────────────────────────────────────┤
│                   Wayland Compositor (Smithay)                   │
│   ┌──────────────┐  ┌────────────┐  ┌────────────────────┐     │
│   │ XDG Shell    │  │ Layer Shell│  │ XWayland           │     │
│   │ (app windows)│  │ (bar/dock) │  │ (X11 compat)       │     │
│   └──────────────┘  └────────────┘  └────────────────────┘     │
├─────────────────────────────────────────────────────────────────┤
│                   Compatibility Layers                           │
│   ┌──────────────┐  ┌────────────┐  ┌────────────────────┐     │
│   │    Wine      │  │  Waydroid  │  │    Darling         │     │
│   │  + Proton    │  │  (LXC)     │  │  + GNUstep         │     │
│   │  + DXVK      │  │            │  │                    │     │
│   │  .exe .msi   │  │  .apk      │  │  .app (exp.)       │     │
│   └──────────────┘  └────────────┘  └────────────────────┘     │
├─────────────────────────────────────────────────────────────────┤
│                   System Services                                │
│   ┌────────┐ ┌──────────┐ ┌──────────┐ ┌──────┐ ┌───────────┐ │
│   │ PipeWi │ │ Network  │ │ Bluetoo  │ │D-Bus │ │ Flatpak   │ │
│   │ re     │ │ Manager  │ │ th       │ │      │ │           │ │
│   └────────┘ └──────────┘ └──────────┘ └──────┘ └───────────┘ │
├─────────────────────────────────────────────────────────────────┤
│                   Graphics Stack                                 │
│   ┌───────────┐  ┌──────────┐  ┌────────────────────────┐      │
│   │   Mesa    │  │  Vulkan  │  │  DRM/KMS (display)     │      │
│   │ (OpenGL)  │  │  ICD     │  │                        │      │
│   └───────────┘  └──────────┘  └────────────────────────┘      │
├─────────────────────────────────────────────────────────────────┤
│                   Linux Kernel (Arch)                             │
│   Drivers: GPU (AMD/Intel/NVIDIA) | Input | Network | Storage   │
├─────────────────────────────────────────────────────────────────┤
│                   Hardware                                       │
└─────────────────────────────────────────────────────────────────┘
```

## Component Breakdown

### 1. Linux Kernel
- Base: Latest stable Arch Linux kernel
- Filesystem: Btrfs (with snapshots & compression)
- Boot: GRUB 2 (UEFI + BIOS)

### 2. Graphics Stack
- Display protocol: Wayland (primary) + XWayland (legacy)
- GPU drivers: Mesa (AMD/Intel), NVIDIA open kernel modules
- 3D API: Vulkan (primary), OpenGL ES (compositor)
- DirectX translation: DXVK (DX9-11), VKD3D-Proton (DX12)

### 3. Compositor (Smithay)
- Language: Rust
- Backend: DRM/KMS for direct rendering
- Input: libinput
- Protocols: XDG Shell, Layer Shell, XWayland

### 4. Desktop Shell
- Top Bar: Brand, clock, system tray
- Dock: Floating, centered, with app indicators
- Launcher: Full-screen app grid
- Windows: Rounded corners, shadows, blur

### 5. Compatibility Layers
- **Wine/Proton**: Win32/Win64 API → POSIX translation
- **Waydroid**: Android container running on shared Linux kernel
- **Darling**: macOS Mach-O → Linux ELF translation (experimental)

### 6. Package Management
- Native: pacman (Arch) + AUR
- Universal: Flatpak
- Windows: Wine prefix management
- Android: APK → Waydroid installer

## Directory Layout (Installed System)

```
/
├── boot/               # Kernel, initramfs, GRUB
├── etc/
│   └── voidx/          # VoidX system configuration
├── usr/
│   ├── bin/
│   │   └── voidx-shell # Desktop shell binary
│   ├── lib/
│   │   └── voidx/      # Installer, compat scripts
│   └── share/
│       └── voidx/      # Branding, themes, wallpapers
└── home/
    └── <user>/
        └── .config/
            └── voidx/  # User shell config (shell.toml)
```
