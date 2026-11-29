#!/bin/bash
# ============================================================
# VoidX OS — Post-Install Configuration
# Runs inside arch-chroot
# ============================================================

USERNAME="$1"
HOSTNAME="$2"
KEYMAP="$3"
DISK="$4"

# ---- Timezone ----
ln -sf /usr/share/zoneinfo/UTC /etc/localtime
hwclock --systohc

# ---- Locale ----
echo "en_US.UTF-8 UTF-8" > /etc/locale.gen
locale-gen
echo "LANG=en_US.UTF-8" > /etc/locale.conf
echo "KEYMAP=$KEYMAP" > /etc/vconsole.conf

# ---- Hostname ----
echo "$HOSTNAME" > /etc/hostname
cat > /etc/hosts << EOF
127.0.0.1   localhost
::1         localhost
127.0.1.1   $HOSTNAME.localdomain $HOSTNAME
EOF

# ---- Create User ----
useradd -m -G wheel,video,audio,input,storage -s /bin/bash "$USERNAME"
echo "Set password for $USERNAME:"
passwd "$USERNAME"

# Allow wheel group sudo
echo "%wheel ALL=(ALL:ALL) ALL" > /etc/sudoers.d/wheel

# ---- Bootloader ----
if [[ -d /sys/firmware/efi/efivars ]]; then
    grub-install --target=x86_64-efi --efi-directory=/boot/efi --bootloader-id=VoidX
else
    grub-install --target=i386-pc "$DISK"
fi

# Customize GRUB
sed -i 's/GRUB_TIMEOUT=5/GRUB_TIMEOUT=3/' /etc/default/grub
sed -i 's/GRUB_DISTRIBUTOR="Arch"/GRUB_DISTRIBUTOR="VoidX"/' /etc/default/grub
grub-mkconfig -o /boot/grub/grub.cfg

# ---- Enable Services ----
systemctl enable NetworkManager
systemctl enable bluetooth
systemctl enable pipewire
systemctl enable voidx-shell 2>/dev/null || true

# ---- VoidX Shell Auto-Login ----
mkdir -p /etc/systemd/system/getty@tty1.service.d
cat > /etc/systemd/system/getty@tty1.service.d/autologin.conf << EOF
[Service]
ExecStart=
ExecStart=-/sbin/agetty --autologin $USERNAME --noclear %I \$TERM
EOF

# ---- User .bash_profile: auto-start Wayland shell ----
cat > /home/$USERNAME/.bash_profile << 'EOF'
# Start VoidX Shell on TTY1
if [[ -z $DISPLAY ]] && [[ $(tty) = /dev/tty1 ]]; then
    exec voidx-shell
fi
EOF
chown "$USERNAME:$USERNAME" /home/$USERNAME/.bash_profile

# ---- Flatpak Setup ----
flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo 2>/dev/null || true

echo "Post-install complete"
