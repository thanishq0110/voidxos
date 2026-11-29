#!/bin/bash
# ============================================================
# VoidX OS — Installer
# TUI-based installer using dialog
# ============================================================

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LOG="/var/log/voidx-install.log"

# Colors
CYAN='\033[0;36m'
NC='\033[0m'

export DIALOGRC=""
TITLE="VoidX OS Installer"

log() { echo "[$(date '+%H:%M:%S')] $*" >> "$LOG"; }

# ---- Welcome ----
dialog --title "$TITLE" --msgbox \
"Welcome to VoidX OS

One OS. Every App. No Limits.

This installer will guide you through:
  1. Disk partitioning
  2. Base system installation
  3. User account setup
  4. Bootloader configuration
  5. Compatibility layers setup

Press OK to begin." 16 50

# ---- Keyboard Layout ----
KEYMAP=$(dialog --title "$TITLE" --menu "Select keyboard layout:" 15 40 5 \
    "us" "US English" \
    "uk" "UK English" \
    "de" "German" \
    "fr" "French" \
    "es" "Spanish" \
    3>&1 1>&2 2>&3) || KEYMAP="us"

loadkeys "$KEYMAP"
log "Keymap: $KEYMAP"

# ---- Detect Disks ----
DISKS=$(lsblk -dpno NAME,SIZE | grep -E '/dev/sd|/dev/nvme|/dev/vd')
DISK_OPTS=()
while IFS= read -r line; do
    dev=$(echo "$line" | awk '{print $1}')
    size=$(echo "$line" | awk '{print $2}')
    DISK_OPTS+=("$dev" "$size")
done <<< "$DISKS"

TARGET_DISK=$(dialog --title "$TITLE" --menu "Select installation disk:" 15 50 5 \
    "${DISK_OPTS[@]}" \
    3>&1 1>&2 2>&3) || exit 1

dialog --title "$TITLE" --yesno \
"WARNING: All data on $TARGET_DISK will be ERASED.

Continue?" 8 40 || exit 1

log "Target disk: $TARGET_DISK"

# ---- Partition Disk ----
source "$SCRIPT_DIR/partition.sh"
partition_disk "$TARGET_DISK"

# ---- Install Base System ----
dialog --title "$TITLE" --infobox "Installing VoidX base system...\nThis may take a few minutes." 5 50

MOUNT_POINT="/mnt"

pacstrap -K "$MOUNT_POINT" \
    base linux linux-firmware \
    networkmanager grub efibootmgr \
    pipewire wireplumber \
    wayland \
    mesa vulkan-icd-loader \
    wine lxc flatpak \
    git vim nano htop fastfetch \
    >> "$LOG" 2>&1

genfstab -U "$MOUNT_POINT" >> "$MOUNT_POINT/etc/fstab"
log "Base system installed"

# ---- User Setup ----
USERNAME=$(dialog --title "$TITLE" --inputbox "Enter your username:" 8 40 \
    3>&1 1>&2 2>&3) || USERNAME="user"

HOSTNAME=$(dialog --title "$TITLE" --inputbox "Enter hostname:" 8 40 "voidx" \
    3>&1 1>&2 2>&3) || HOSTNAME="voidx"

# ---- Chroot & Configure ----
cp "$SCRIPT_DIR/postinstall.sh" "$MOUNT_POINT/tmp/postinstall.sh"
chmod +x "$MOUNT_POINT/tmp/postinstall.sh"

arch-chroot "$MOUNT_POINT" /tmp/postinstall.sh \
    "$USERNAME" "$HOSTNAME" "$KEYMAP" "$TARGET_DISK"

# ---- Done ----
dialog --title "$TITLE" --msgbox \
"VoidX OS has been installed successfully!

Username: $USERNAME
Hostname: $HOSTNAME

Remove the installation media and reboot.

Welcome to VoidX." 12 50

log "Installation complete"
