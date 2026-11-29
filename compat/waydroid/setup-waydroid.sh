#!/bin/bash
# ============================================================
# VoidX OS — Waydroid Setup
# Enables Android application support
# ============================================================

set -euo pipefail

log() { echo "[VoidX:Android] $*"; }

log "Setting up Android application compatibility..."

# ---- Install Waydroid ----
# Waydroid is typically in the AUR
if ! command -v waydroid &>/dev/null; then
    log "Installing Waydroid from AUR..."

    # Ensure yay or paru is available
    if command -v yay &>/dev/null; then
        AUR_HELPER="yay"
    elif command -v paru &>/dev/null; then
        AUR_HELPER="paru"
    else
        log "Installing yay (AUR helper)..."
        git clone https://aur.archlinux.org/yay-bin.git /tmp/yay-bin
        cd /tmp/yay-bin && makepkg -si --noconfirm
        AUR_HELPER="yay"
    fi

    $AUR_HELPER -S --noconfirm waydroid
fi

# ---- Install LXC & dependencies ----
sudo pacman -S --noconfirm --needed lxc dnsmasq

# ---- Initialize Waydroid ----
log "Initializing Waydroid (downloading Android image)..."
sudo waydroid init -s GAPPS  # Include Google Play Services

# ---- Enable Waydroid service ----
sudo systemctl enable waydroid-container
sudo systemctl start waydroid-container

# ---- Configure multi-window mode ----
# Run Android apps in individual windows (not full-screen)
waydroid prop set persist.waydroid.multi_windows true

# ---- File associations ----
mkdir -p "$HOME/.local/share/applications"
cat > "$HOME/.local/share/applications/voidx-waydroid.desktop" << 'EOF'
[Desktop Entry]
Type=Application
Name=Android App (Waydroid)
Comment=Run Android applications via Waydroid
Exec=waydroid app launch %f
MimeType=application/vnd.android.package-archive;
Icon=waydroid
NoDisplay=true
EOF

xdg-mime default voidx-waydroid.desktop application/vnd.android.package-archive

# ---- Install APK handler ----
cat > /usr/local/bin/voidx-apk-install << 'SCRIPT'
#!/bin/bash
# Install and launch an Android APK
APK_PATH="$1"
if [[ -z "$APK_PATH" ]]; then
    echo "Usage: voidx-apk-install <path/to/app.apk>"
    exit 1
fi
waydroid app install "$APK_PATH"
echo "APK installed. Launch from the VoidX app grid."
SCRIPT
sudo chmod +x /usr/local/bin/voidx-apk-install

log "Android compatibility ready!"
log "  - Install APK: voidx-apk-install /path/to/app.apk"
log "  - Or just double-click any .apk file"
