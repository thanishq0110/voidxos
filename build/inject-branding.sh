#!/bin/bash
# ============================================================
# VoidX OS — Boot Branding Injector
# Replaces Arch Linux branding in the releng profile
# with VoidX OS branding
# ============================================================

inject_branding() {
    local PROFILE_DIR="$1"

    # ---- BIOS syslinux boot menu ----
    local SYSLINUX_DIR="$PROFILE_DIR/syslinux"
    mkdir -p "$SYSLINUX_DIR"

    # Copy our custom syslinux config (shows "VoidX OS" not "Arch Linux")
    cp "$(dirname "$0")/syslinux/archiso_sys-linux.cfg" "$SYSLINUX_DIR/archiso_sys-linux.cfg"

    # Replace any remaining Arch Linux references in syslinux configs
    for f in "$SYSLINUX_DIR"/*.cfg; do
        [[ -f "$f" ]] && sed -i \
            -e 's/Arch Linux/VoidX OS/g' \
            -e 's/arch linux/VoidX OS/g' \
            "$f"
    done

    # ---- UEFI systemd-boot menu ----
    local EFI_DIR="$PROFILE_DIR/efiboot/loader/entries"
    mkdir -p "$EFI_DIR"
    cp "$(dirname "$0")/grub/grub.cfg" "$PROFILE_DIR/grub/grub.cfg" 2>/dev/null || true

    # ---- /etc/os-release ----
    local AIROOTFS="$PROFILE_DIR/airootfs"
    mkdir -p "$AIROOTFS/etc"
    cat > "$AIROOTFS/etc/os-release" << 'EOF'
NAME="VoidX OS"
PRETTY_NAME="VoidX OS"
ID=voidxos
ID_LIKE=arch
BUILD_ID=rolling
ANSI_COLOR="0;36"
HOME_URL="https://voidxos.com"
DOCUMENTATION_URL="https://voidxos.com/docs"
SUPPORT_URL="https://voidxos.com/support"
BUG_REPORT_URL="https://github.com/thanishq0110/voidxos/issues"
PRIVACY_POLICY_URL="https://voidxos.com/privacy"
LOGO="voidxos-logo"
EOF

    # ---- /etc/hostname ----
    echo "voidx" > "$AIROOTFS/etc/hostname"

    # ---- /etc/issue (TTY login banner) ----
    mkdir -p "$AIROOTFS/etc"
    cat > "$AIROOTFS/etc/issue" << 'EOF'

 ██╗   ██╗ ██████╗ ██╗██████╗ ██╗  ██╗
 ██║   ██║██╔═══██╗██║██╔══██╗╚██╗██╔╝
 ╚██╗ ██╔╝██║   ██║██║██║  ██║ ██╔██╗
  ╚████╔╝ ╚██████╔╝██║██████╔╝██╔╝ ██╗
   ╚═══╝   ╚═════╝ ╚═╝╚═════╝╚═╝  ╚═╝

  One OS. Every App. No Limits.

  Kernel: \r on \m  |  \l

EOF

    # ---- /etc/motd (message after login) ----
    cat > "$AIROOTFS/etc/motd" << 'EOF'

Welcome to VoidX OS!

  To install VoidX OS, run:  install-voidx
  Documentation:             https://voidxos.com/docs

EOF

    echo "[VoidX] Branding injected"
}
