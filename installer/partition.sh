#!/bin/bash
# ============================================================
# VoidX OS — Disk Partitioning
# Handles both UEFI and BIOS systems
# ============================================================

partition_disk() {
    local disk="$1"
    local mount_point="/mnt"

    # Detect boot mode
    if [[ -d /sys/firmware/efi/efivars ]]; then
        BOOT_MODE="uefi"
    else
        BOOT_MODE="bios"
    fi

    echo "Boot mode: $BOOT_MODE" >> /var/log/voidx-install.log

    # Wipe existing partitions
    wipefs -af "$disk"
    sgdisk -Z "$disk"

    if [[ "$BOOT_MODE" == "uefi" ]]; then
        # GPT layout for UEFI
        # Partition 1: EFI System Partition (512MB)
        # Partition 2: Root (remaining space, btrfs)
        sgdisk -n 1:0:+512M -t 1:ef00 -c 1:"EFI" "$disk"
        sgdisk -n 2:0:0 -t 2:8300 -c 2:"VoidX" "$disk"

        # Format
        mkfs.fat -F 32 -n EFI "${disk}1" 2>/dev/null || mkfs.fat -F 32 -n EFI "${disk}p1"
        mkfs.btrfs -f -L VoidX "${disk}2" 2>/dev/null || mkfs.btrfs -f -L VoidX "${disk}p2"

        # Mount
        local root_part="${disk}2"
        local efi_part="${disk}1"
        [[ -b "${disk}p2" ]] && root_part="${disk}p2" && efi_part="${disk}p1"

        mount "$root_part" "$mount_point"

        # Create btrfs subvolumes
        btrfs subvolume create "$mount_point/@"
        btrfs subvolume create "$mount_point/@home"
        btrfs subvolume create "$mount_point/@snapshots"
        umount "$mount_point"

        # Remount with subvolumes
        mount -o subvol=@,compress=zstd,noatime "$root_part" "$mount_point"
        mkdir -p "$mount_point/home" "$mount_point/.snapshots" "$mount_point/boot/efi"
        mount -o subvol=@home,compress=zstd,noatime "$root_part" "$mount_point/home"
        mount -o subvol=@snapshots,compress=zstd,noatime "$root_part" "$mount_point/.snapshots"
        mount "$efi_part" "$mount_point/boot/efi"

    else
        # MBR layout for BIOS
        # Partition 1: Root (entire disk, btrfs)
        echo -e "o\nn\np\n1\n\n\nw" | fdisk "$disk"

        local root_part="${disk}1"
        [[ -b "${disk}p1" ]] && root_part="${disk}p1"

        mkfs.btrfs -f -L VoidX "$root_part"

        mount "$root_part" "$mount_point"
        btrfs subvolume create "$mount_point/@"
        btrfs subvolume create "$mount_point/@home"
        umount "$mount_point"

        mount -o subvol=@,compress=zstd,noatime "$root_part" "$mount_point"
        mkdir -p "$mount_point/home"
        mount -o subvol=@home,compress=zstd,noatime "$root_part" "$mount_point/home"
    fi

    echo "Partitioning complete" >> /var/log/voidx-install.log
}
