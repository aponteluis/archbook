#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

HOME_FILES=(
    ".bash_profile"
    ".bashrc"
    ".config/sway/config"
    ".config/waybar/config.jsonc"
    ".config/waybar/style.css"
    ".config/foot/foot.ini"
    ".config/rofi/config.rasi"
    ".config/dunst/dunstrc"
    ".config/fastfetch/config.jsonc"
    ".config/cava/config"
    ".config/gtk-3.0/settings.ini"
    ".config/gtk-4.0/settings.ini"
    ".config/gtk-3.0/gtk.css"
    ".config/gtk-4.0/gtk.css"
    ".config/xdg-desktop-portal/sway-portals.conf"
    ".local/bin/audio-cycle"
    ".local/bin/power-menu"
    ".local/bin/hz-toggle"
    ".config/librewolf/librewolf/librewolf.overrides.cfg"
    ".librewolf/librewolf.overrides.cfg"
    ".local/bin/arch-audit"
    ".local/bin/screen-rec"
    ".local/bin/bt-jlab"
    ".local/bin/mpv-clip"
    ".config/mimeapps.list"
    ".config/mpv/mpv.conf"
    ".config/zathura/zathurarc"
    ".config/imv/config"
    ".local/bin/maint/arch-clean"
    ".local/bin/maint/arch-update"
    ".local/bin/maint/arch-health"
    ".local/bin/maint/arch-sync"
    ".local/bin/maint/sysdump"
    ".local/bin/maint/verify-archbook"
    ".local/bin/maint/audit-archbook"
    ".local/bin/maint/generate-snapshot"
)

SYSTEM_FILES=(
    "/etc/environment"
    "/etc/fstab"
    "/etc/locale.conf"
    "/etc/vconsole.conf"
    "/etc/mkinitcpio.conf"
    "/etc/kernel/cmdline"
    "/etc/cmdline.d/10-quiet.conf"
    "/etc/modules-load.d/coretemp.conf"
    "/etc/sysctl.d/20-quiet-printk.conf"
    "/etc/sysctl.d/99-archbook-vm.conf"
    "/etc/systemd/zram-generator.conf"
    "/etc/systemd/journald.conf.d/00-size.conf"
    "/etc/systemd/network/20-wlan.network"
    "/etc/systemd/system/thermald.service.d/10-wait-sensors.conf"
    "/etc/tlp.d/01-archbook.conf"
    "/boot/loader/loader.conf"
)

copy_file() {
    local src="$1" dst="$2"
    mkdir -p "$(dirname "$dst")"
    if [ -r "$src" ]; then
        cp -p "$src" "$dst"
    else
        sudo cat "$src" > "$dst"
    fi
}

echo "==> Syncing /home/$USER configs..."
for rel in "${HOME_FILES[@]}"; do
    src="$HOME/$rel"
    if [ -f "$src" ]; then
        copy_file "$src" "$REPO_DIR/home/$rel"
        echo "  [OK] home/$rel"
    else
        echo "  [SKIP] missing: $src"
    fi
done

echo "==> Syncing system & boot configs..."
for src in "${SYSTEM_FILES[@]}"; do
    if [ -f "$src" ] || sudo test -f "$src" 2>/dev/null; then
        copy_file "$src" "$REPO_DIR/system$src"
        echo "  [OK] system$src"
    else
        echo "  [SKIP] not present: $src"
    fi
done

echo "==> Exporting package and systemd service inventories..."
mkdir -p "$REPO_DIR/system/inventory"
pacman -Qqe | sort > "$REPO_DIR/system/inventory/pkglist-explicit.txt"
systemctl list-unit-files --state=enabled --no-legend | awk '{print $1}' | sort > "$REPO_DIR/system/inventory/services-system-enabled.txt"
systemctl list-unit-files --state=masked --no-legend | awk '{print $1}' | sort > "$REPO_DIR/system/inventory/services-system-masked.txt"
systemctl --user list-unit-files --state=enabled --no-legend | awk '{print $1}' | sort > "$REPO_DIR/system/inventory/services-user-enabled.txt"

echo ""
echo "==> Sync complete. Current repo status:"
git -C "$REPO_DIR" status -s
