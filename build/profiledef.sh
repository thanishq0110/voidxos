#!/bin/bash
# VoidX OS — Archiso Profile Definition

iso_name="voidxos"
iso_label="VOIDXOS_$(date +%Y%m)"
iso_publisher="VoidX OS <https://voidxos.com>"
iso_application="VoidX OS Live/Install Media"
iso_version="$(date +%Y.%m.%d)"
install_dir="arch"
buildmodes=('iso')
bootmodes=(
    'bios.syslinux'
    'uefi.systemd-boot'
)
arch="x86_64"
pacman_conf="pacman.conf"
airootfs_image_type="squashfs"
airootfs_image_tool_options=('-comp' 'zstd' '-Xcompression-level' '15' '-b' '1M')
file_permissions=(
    ["/usr/lib/voidx/install.sh"]="0:0:755"
    ["/usr/lib/voidx/partition.sh"]="0:0:755"
    ["/usr/lib/voidx/postinstall.sh"]="0:0:755"
)
