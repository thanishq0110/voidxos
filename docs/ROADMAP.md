# VoidX OS — Development Roadmap

> One OS. Every App. No Limits.

## Phase 1: Foundation (Weeks 1–6)
- [x] Project structure & build system
- [x] Arch Linux base configuration
- [x] ISO build script (archiso)
- [x] Package list & system config
- [x] Installer (TUI-based)
- [x] Shell skeleton (Rust + Smithay)
- [ ] Build first bootable ISO
- [ ] Boot on real hardware / VM
- [ ] Basic TTY with VoidX branding

## Phase 2: Wayland Compositor (Weeks 7–14)
- [ ] DRM/KMS backend (direct rendering)
- [ ] libinput integration (keyboard, mouse, touchpad)
- [ ] Basic window management (open, close, move, resize)
- [ ] XDG shell protocol (application windows)
- [ ] XWayland support (X11 app compatibility)
- [ ] GPU rendering pipeline (OpenGL ES)
- [ ] Multi-monitor support

## Phase 3: Desktop Shell UI (Weeks 15–22)
- [ ] Top bar rendering (branding, clock, system tray)
- [ ] Floating dock (pinned apps, running indicators)
- [ ] App launcher (grid view)
- [ ] Window decorations (rounded corners, shadows, titlebar)
- [ ] Wallpaper rendering
- [ ] Theme engine (TOML-based)
- [ ] Keyboard shortcuts (Ctrl+K search, Alt+Tab, etc.)
- [ ] Notifications system

## Phase 4: Windows Compatibility (Weeks 23–28)
- [ ] Wine integration (auto Wine prefix management)
- [ ] .exe/.msi file association (double-click to run)
- [ ] DXVK/VKD3D-Proton (DirectX → Vulkan)
- [ ] Proton-GE for gaming
- [ ] Wine app icons in dock & launcher
- [ ] Windows app settings panel

## Phase 5: Android Compatibility (Weeks 29–34)
- [ ] Waydroid container integration
- [ ] Multi-window mode (Android apps as desktop windows)
- [ ] APK installer (double-click .apk)
- [ ] Google Play Services (optional)
- [ ] Android app icons in dock & launcher
- [ ] Clipboard sharing (Android ↔ Desktop)

## Phase 6: macOS Compatibility — Experimental (Weeks 35–42)
- [ ] Darling integration
- [ ] GNUstep (Cocoa/AppKit)
- [ ] Basic Mach-O binary execution
- [ ] Swift runtime support
- [ ] Limited .app bundle support

## Phase 7: Unified App Store (Weeks 43–50)
- [ ] Store backend (catalog, search, categories)
- [ ] Store frontend (native app)
- [ ] Platform tabs (All / Linux / Windows / Android / Mac)
- [ ] One-click install (auto-detects compat layer)
- [ ] User reviews & ratings
- [ ] Auto-updates

## Phase 8: Polish & Release (Weeks 51+)
- [ ] Custom themes & widgets engine
- [ ] Privacy dashboard (permissions, telemetry = zero)
- [ ] Settings app (network, display, audio, accounts)
- [ ] File manager
- [ ] Screenshot & screen recording
- [ ] Hardware support testing (Intel, AMD, NVIDIA)
- [ ] Documentation & website
- [ ] Community beta release
- [ ] Bug fixes & stabilization

## Future Ideas
- [ ] AI assistant integration (local LLM)
- [ ] Cloud sync (settings, files)
- [ ] Remote desktop
- [ ] Containerized app sandboxing
- [ ] ARM support (laptops, SBCs)
- [ ] Custom boot splash animation
