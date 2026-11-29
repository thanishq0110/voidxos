#!/bin/bash
# ============================================================
# VoidX OS — Wine/Proton Setup
# Enables Windows application support
# ============================================================

set -euo pipefail

log() { echo "[VoidX:Wine] $*"; }

log "Setting up Windows application compatibility..."

# ---- Install Wine (should already be in packages) ----
if ! command -v wine &>/dev/null; then
    log "Installing Wine..."
    sudo pacman -S --noconfirm wine wine-mono wine-gecko winetricks \
        lib32-vulkan-icd-loader lib32-mesa lib32-gnutls lib32-sdl2
fi

# ---- Install Proton (via Steam or standalone) ----
# Proton-GE for non-Steam games
log "Setting up Proton-GE..."
PROTON_DIR="$HOME/.local/share/proton"
mkdir -p "$PROTON_DIR"

# ---- DXVK (DirectX to Vulkan) ----
log "Installing DXVK..."
if command -v winetricks &>/dev/null; then
    WINEPREFIX="$HOME/.wine" winetricks -q dxvk
fi

# ---- Default Wine prefix ----
log "Initializing default Wine prefix..."
WINEPREFIX="$HOME/.wine" wineboot -u 2>/dev/null || true

# ---- File associations ----
# Register .exe and .msi to open with Wine
mkdir -p "$HOME/.local/share/applications"
cat > "$HOME/.local/share/applications/voidx-wine.desktop" << 'EOF'
[Desktop Entry]
Type=Application
Name=Windows App (Wine)
Comment=Run Windows applications via Wine
Exec=wine %f
MimeType=application/x-ms-dos-executable;application/x-msi;
Icon=wine
NoDisplay=true
EOF

# Register MIME types
xdg-mime default voidx-wine.desktop application/x-ms-dos-executable
xdg-mime default voidx-wine.desktop application/x-msi

log "Windows compatibility ready!"
log "  - Run .exe: wine /path/to/app.exe"
log "  - Or just double-click any .exe file"
