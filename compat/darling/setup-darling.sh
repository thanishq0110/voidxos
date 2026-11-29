#!/bin/bash
# ============================================================
# VoidX OS — Darling Setup (Experimental)
# Enables macOS application support
# ============================================================

set -euo pipefail

log() { echo "[VoidX:macOS] $*"; }

log "Setting up macOS application compatibility (EXPERIMENTAL)..."
log ""
log "⚠  WARNING: macOS compatibility is experimental."
log "   - Only open-source macOS apps are reliably supported"
log "   - Cocoa/AppKit support is partial (via GNUstep)"
log "   - Metal GPU API is NOT supported (OpenGL only)"
log "   - Commercial Mac apps (Adobe, Final Cut) will NOT work"
log ""

# ---- Install build dependencies ----
sudo pacman -S --noconfirm --needed \
    cmake clang llvm \
    libxml2 icu \
    python python-pip \
    fuse2

# ---- Install GNUstep (Cocoa/AppKit reimplementation) ----
log "Installing GNUstep..."
if ! command -v gnustep-config &>/dev/null; then
    if command -v yay &>/dev/null; then
        yay -S --noconfirm gnustep-base gnustep-gui gnustep-back
    else
        log "GNUstep not available — skipping"
    fi
fi

# ---- Build Darling from source ----
log "Building Darling (this takes a while)..."

DARLING_DIR="/opt/darling"
if [[ ! -d "$DARLING_DIR" ]]; then
    sudo mkdir -p "$DARLING_DIR"
    cd /tmp

    if [[ ! -d "darling" ]]; then
        git clone --recursive https://github.com/darlinghq/darling.git
    fi

    cd darling
    mkdir -p build && cd build
    cmake .. \
        -DCMAKE_INSTALL_PREFIX=/usr \
        -DCMAKE_BUILD_TYPE=Release
    make -j$(nproc)
    sudo make install

    log "Darling built and installed"
else
    log "Darling already installed"
fi

# ---- File associations ----
mkdir -p "$HOME/.local/share/applications"
cat > "$HOME/.local/share/applications/voidx-darling.desktop" << 'EOF'
[Desktop Entry]
Type=Application
Name=macOS App (Darling)
Comment=Run macOS applications via Darling (experimental)
Exec=darling shell %f
MimeType=application/x-apple-diskimage;
Icon=darling
NoDisplay=true
EOF

log ""
log "macOS compatibility installed (experimental)!"
log "  - Run macOS binary: darling shell /path/to/app"
log "  - Status: EXPERIMENTAL — expect limited compatibility"
