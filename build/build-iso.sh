#!/bin/bash
# ============================================================
# VoidX OS — ISO Build Script
# Builds a bootable Arch-based ISO using archiso
# ============================================================

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"
OUT_DIR="${1:-$PROJECT_DIR/out}"
WORK_DIR="/tmp/voidx-work"
PROFILE_DIR="$WORK_DIR/profile"
ISO_NAME="voidxos"
ISO_VERSION="$(date +%Y.%m.%d)"

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
CYAN='\033[0;36m'
NC='\033[0m'

log()  { echo -e "${CYAN}[VoidX]${NC} $*"; }
ok()   { echo -e "${GREEN}[  OK ]${NC} $*"; }
err()  { echo -e "${RED}[FAIL]${NC} $*"; exit 1; }

# ---- Pre-flight checks ----
log "VoidX OS ISO Builder v${ISO_VERSION}"
log "======================================"

[[ $EUID -eq 0 ]] || err "Must run as root (sudo ./build-iso.sh)"
command -v mkarchiso &>/dev/null || err "archiso not installed. Run: pacman -S archiso"

# ---- Setup archiso profile ----
log "Setting up archiso profile..."
mkdir -p "$PROFILE_DIR"

# Copy releng profile as base
cp -r /usr/share/archiso/configs/releng/* "$PROFILE_DIR/"

# Override with VoidX customizations
cp "$SCRIPT_DIR/profiledef.sh" "$PROFILE_DIR/profiledef.sh"
cp "$SCRIPT_DIR/pacman.conf" "$PROFILE_DIR/pacman.conf"

# Merge releng's required live-boot packages with VoidX packages
cat "$PROJECT_DIR/config/packages.x86_64" >> "$PROFILE_DIR/packages.x86_64"

# ---- Inject VoidX branding ----
log "Injecting VoidX branding..."
source "$SCRIPT_DIR/inject-branding.sh"
inject_branding "$PROFILE_DIR"

# ---- Copy VoidX system configs ----
log "Injecting VoidX system configuration..."
AIROOTFS="$PROFILE_DIR/airootfs"
mkdir -p "$AIROOTFS/etc"

cp "$PROJECT_DIR/config/hostname" "$AIROOTFS/etc/hostname"
cp "$PROJECT_DIR/config/locale.conf" "$AIROOTFS/etc/locale.conf"
cp "$PROJECT_DIR/config/vconsole.conf" "$AIROOTFS/etc/vconsole.conf"

# ---- Copy VoidX shell binary (if built) ----
SHELL_BIN="$PROJECT_DIR/shell/target/release/voidx-shell"
if [[ -f "$SHELL_BIN" ]]; then
    log "Including VoidX Shell binary..."
    mkdir -p "$AIROOTFS/usr/bin"
    cp "$SHELL_BIN" "$AIROOTFS/usr/bin/voidx-shell"
    chmod +x "$AIROOTFS/usr/bin/voidx-shell"
    ok "Shell binary included"
else
    log "Shell not built yet — using stub shell..."
    mkdir -p "$AIROOTFS/usr/bin"
    cp "$SCRIPT_DIR/voidx-shell-stub.sh" "$AIROOTFS/usr/bin/voidx-shell"
    chmod +x "$AIROOTFS/usr/bin/voidx-shell"
fi

# ---- Copy installer ----
log "Including VoidX installer..."
mkdir -p "$AIROOTFS/usr/lib/voidx"
cp "$PROJECT_DIR/installer/"*.sh "$AIROOTFS/usr/lib/voidx/"
chmod +x "$AIROOTFS/usr/lib/voidx/"*.sh

# ---- Copy branding ----
log "Including branding assets..."
mkdir -p "$AIROOTFS/usr/share/voidx"
cp -r "$PROJECT_DIR/branding/" "$AIROOTFS/usr/share/voidx/branding/" 2>/dev/null || true

# ---- Copy compatibility layer setup scripts ----
log "Including compatibility layer scripts..."
mkdir -p "$AIROOTFS/usr/lib/voidx/compat"
cp "$PROJECT_DIR/compat/wine/setup-wine.sh" "$AIROOTFS/usr/lib/voidx/compat/" 2>/dev/null || true
cp "$PROJECT_DIR/compat/waydroid/setup-waydroid.sh" "$AIROOTFS/usr/lib/voidx/compat/" 2>/dev/null || true
cp "$PROJECT_DIR/compat/darling/setup-darling.sh" "$AIROOTFS/usr/lib/voidx/compat/" 2>/dev/null || true

# ---- Auto-start VoidX shell on boot ----
mkdir -p "$AIROOTFS/etc/systemd/system"
cat > "$AIROOTFS/etc/systemd/system/voidx-shell.service" << 'EOF'
[Unit]
Description=VoidX Desktop Shell
After=graphical.target
Wants=graphical.target

[Service]
Type=simple
User=voidx
ExecStart=/usr/bin/voidx-shell
Restart=on-failure
RestartSec=3

[Install]
WantedBy=graphical.target
EOF

# ---- Build the ISO ----
log "Building ISO image..."
mkdir -p "$OUT_DIR"

mkarchiso -v \
    -w "$WORK_DIR/build" \
    -o "$OUT_DIR" \
    "$PROFILE_DIR"

mv "$OUT_DIR"/${ISO_NAME}-*-x86_64.iso "$OUT_DIR/voidxos.iso"

ok "ISO built successfully!"
ok "Output: $OUT_DIR/voidxos.iso"
log ""
log "Next steps:"
log "  1. Flash to USB:  dd if=$OUT_DIR/${ISO_NAME}-*.iso of=/dev/sdX bs=4M status=progress"
log "  2. Boot from USB and run the VoidX installer"
log ""
