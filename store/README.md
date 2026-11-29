# VoidX Unified App Store

> One store. Every platform.

## Overview

The VoidX App Store provides a unified interface to discover, install, and
manage applications from all supported platforms:

- 🐧 **Linux** — Native packages (pacman, Flatpak, AppImage)
- 🪟 **Windows** — Windows apps (auto-configured Wine prefix)
- 🤖 **Android** — Android apps (installed to Waydroid)
- 🍎 **macOS** — macOS apps (via Darling, experimental)

## Architecture

```
┌─────────────────────────────────┐
│       Store Frontend (UI)       │
│   - Browse / Search / Install   │
│   - Platform filter tabs        │
│   - Ratings & reviews           │
├─────────────────────────────────┤
│       Store Backend (API)       │
│   - App catalog & metadata      │
│   - Download management         │
│   - Auto-update service         │
├─────────────────────────────────┤
│    Platform Install Handlers    │
│   ┌───────┐┌───────┐┌────────┐ │
│   │pacman ││ Wine  ││Waydroid│ │
│   │flatpak││prefix ││  apk   │ │
│   └───────┘└───────┘└────────┘ │
└─────────────────────────────────┘
```

## Status

🚧 **Not yet implemented** — This is on the roadmap for Phase 7.

## Tech Stack (Planned)

- Frontend: Rust + Iced (native GUI) or GTK4
- Backend: Local SQLite catalog + remote API
- Downloads: HTTP with resume support
- Updates: Background service with notifications
