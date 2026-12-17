#!/usr/bin/env bash
set -euo pipefail

if [ "$(id -u)" -eq 0 ]; then
    echo "Run as your normal user, not root." >&2
    exit 1
fi

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BACKUP_DIR="$HOME/.archbook-backup-$(date +%Y%m%d_%H%M%S)"
BACKUP_USED=0
DRY_RUN=0
HOME_ONLY=0
NO_PKGS=0
NEED_MKINITCPIO=0
NEED_SYSCTL=0
NEED_SYSTEMD_RELOAD=0
NEED_TLP=0

for arg in "$@"; do
    case "$arg" in
        --dry-run|-n) DRY_RUN=1 ;;
        --home) HOME_ONLY=1 ;;
        --no-pkgs) NO_PKGS=1 ;;
        -h|--help)
            printf 'Usage: %s [--dry-run] [--home] [--no-pkgs]\n' "$0"
            exit 0
            ;;
        *)
            printf 'Unknown option: %s\n' "$arg" >&2
            exit 1
            ;;
    esac
done

files_equal() {
    local src="$1" dst="$2"
    if [ -r "$dst" ]; then
        cmp -s "$src" "$dst"
    else
        sudo cmp -s "$src" "$dst"
    fi
}

backup_home() {
    local target="$1" rel="$2"
    local bdst="$BACKUP_DIR/home/$rel"
    mkdir -p "$(dirname "$bdst")"
    cp -p "$target" "$bdst"
    BACKUP_USED=1
}

backup_system() {
    local target="$1" rel="$2"
    local bdst="$BACKUP_DIR/system/$rel"
    mkdir -p "$(dirname "$bdst")"
    sudo cat "$target" > "$bdst"
    BACKUP_USED=1
}

is_blocked_system_file() {
    case "$1" in
        etc/fstab|etc/kernel/cmdline|etc/sudoers.d/*|boot/*) return 0 ;;
        *) return 1 ;;
    esac
}

install_packages() {
    local pkgfile="$REPO_DIR/system/inventory/pkglist-explicit.txt"
    echo "==> Checking packages from inventory..."
    if [ ! -f "$pkgfile" ]; then
        echo "  [SKIP] pkglist-explicit.txt not found"
        return
    fi

    local repo_pkgs installed_pkgs
    repo_pkgs=$(pacman -Slq 2>/dev/null | sort -u || true)
    if [ -z "$repo_pkgs" ]; then
        if [ "$DRY_RUN" -eq 1 ]; then
            echo "  [WARN] pacman sync database is empty; run 'sudo pacman -Syu' first"
            return
        fi
        sudo pacman -Syu
        repo_pkgs=$(pacman -Slq | sort -u)
    fi
    installed_pkgs=$(pacman -Qq | sort -u)

    local missing_official=()
    local missing_aur=()
    local pkg
    while IFS= read -r pkg; do
        [ -z "$pkg" ] && continue
        if grep -qxF "$pkg" <<< "$installed_pkgs"; then
            continue
        fi
        if grep -qxF "$pkg" <<< "$repo_pkgs"; then
            missing_official+=("$pkg")
        else
            missing_aur+=("$pkg")
        fi
    done < "$pkgfile"

    if [ "${#missing_official[@]}" -eq 0 ]; then
        echo "  [OK] all official packages already installed"
    elif [ "$DRY_RUN" -eq 1 ]; then
        printf '  [PLAN] install official (%d): %s\n' "${#missing_official[@]}" "${missing_official[*]}"
    else
        sudo pacman -S --needed "${missing_official[@]}"
    fi

    if [ "${#missing_aur[@]}" -gt 0 ]; then
        printf '  [MANUAL] non-repo packages to install separately: %s\n' "${missing_aur[*]}"
    fi
}

deploy_home() {
    echo "==> Deploying home/ dotfiles and scripts..."
    if [ ! -d "$REPO_DIR/home" ]; then
        echo "  [SKIP] home/ directory not found"
        return
    fi

    if [ "$DRY_RUN" -eq 0 ]; then
        mkdir -p "$HOME/Pictures/wallpapers" "$HOME/Pictures/screenshots" "$HOME/Pictures/recordings" "$HOME/Videos/recordings" "$HOME/Pictures/Camera" "$HOME/Videos/Camera" "$HOME/.local/bin/maint"
    fi

    local src rel dst
    while IFS= read -r src; do
        rel="${src#"$REPO_DIR/home/"}"
        dst="$HOME/$rel"
        if [ -f "$dst" ] && cmp -s "$src" "$dst"; then
            echo "  [OK] unchanged: ~/$rel"
            continue
        fi
        if [ "$DRY_RUN" -eq 1 ]; then
            if [ -f "$dst" ]; then
                echo "  [PLAN] update: ~/$rel"
            else
                echo "  [PLAN] create: ~/$rel"
            fi
            continue
        fi
        if [ -f "$dst" ]; then
            backup_home "$dst" "$rel"
        fi
        mkdir -p "$(dirname "$dst")"
        cp -p "$src" "$dst"
        if [ -x "$src" ]; then
            chmod +x "$dst"
        fi
        echo "  [APPLIED] ~/$rel"
    done < <(find "$REPO_DIR/home" -type f | sort)
}

deploy_system() {
    echo "==> Deploying safe system/etc/ configs..."
    if [ ! -d "$REPO_DIR/system/etc" ]; then
        echo "  [SKIP] system/etc/ directory not found"
        return
    fi

    local src rel dst
    while IFS= read -r src; do
        rel="${src#"$REPO_DIR/system/"}"
        dst="/$rel"
        if is_blocked_system_file "$rel"; then
            echo "  [PROTECTED] skipped: $dst"
            continue
        fi
        if [ -f "$dst" ] && files_equal "$src" "$dst"; then
            echo "  [OK] unchanged: $dst"
            continue
        fi
        if [ "$DRY_RUN" -eq 1 ]; then
            if [ -f "$dst" ]; then
                echo "  [PLAN] update: $dst"
            else
                echo "  [PLAN] create: $dst"
            fi
            continue
        fi
        if [ -f "$dst" ] || sudo test -f "$dst" 2>/dev/null; then
            backup_system "$dst" "$rel"
        fi
        sudo install -D -m 644 -o root -g root "$src" "$dst"
        echo "  [APPLIED] $dst"

        case "$rel" in
            etc/mkinitcpio.conf|etc/cmdline.d/*) NEED_MKINITCPIO=1 ;;
            etc/sysctl.d/*) NEED_SYSCTL=1 ;;
            etc/systemd/*) NEED_SYSTEMD_RELOAD=1 ;;
            etc/tlp.d/*) NEED_TLP=1 ;;
        esac
    done < <(find "$REPO_DIR/system/etc" -type f | sort)

    if [ -d "$REPO_DIR/system/boot" ]; then
        echo "  [PROTECTED] skipped: /boot/* (review manually)"
    fi

    if [ "$DRY_RUN" -eq 0 ]; then
        if [ "$NEED_SYSTEMD_RELOAD" -eq 1 ]; then
            sudo systemctl daemon-reload
        fi
        if [ "$NEED_SYSCTL" -eq 1 ]; then
            sudo sysctl --system >/dev/null
        fi
        if [ "$NEED_TLP" -eq 1 ] && command -v tlp >/dev/null 2>&1; then
            sudo tlp start >/dev/null || true
        fi
        if [ "$NEED_MKINITCPIO" -eq 1 ]; then
            echo "  [NOTICE] mkinitcpio.conf or cmdline.d changed: run 'sudo mkinitcpio -P'."
        fi
    fi
}

apply_services() {
    echo "==> Checking systemd services..."
    local sys_en="$REPO_DIR/system/inventory/services-system-enabled.txt"
    local sys_mask="$REPO_DIR/system/inventory/services-system-masked.txt"
    local usr_en="$REPO_DIR/system/inventory/services-user-enabled.txt"
    local unit state

    if [ -f "$sys_en" ]; then
        while IFS= read -r unit; do
            [ -z "$unit" ] && continue
            [[ "$unit" == *@.* ]] && continue
            state=$(systemctl is-enabled "$unit" 2>/dev/null || true)
            if [ "$state" = "enabled" ] || [ "$state" = "static" ] || [ "$state" = "indirect" ]; then
                continue
            fi
            if [ -z "$state" ]; then
                echo "  [SKIP] unit not installed: $unit"
                continue
            fi
            if [ "$DRY_RUN" -eq 1 ]; then
                echo "  [PLAN] enable system unit: $unit"
            else
                sudo systemctl enable "$unit" && echo "  [ENABLED] $unit" || echo "  [WARN] failed to enable: $unit"
            fi
        done < "$sys_en"
    fi

    if [ -f "$sys_mask" ]; then
        while IFS= read -r unit; do
            [ -z "$unit" ] && continue
            [[ "$unit" == *@.* ]] && continue
            state=$(systemctl is-enabled "$unit" 2>/dev/null || true)
            if [ "$state" = "masked" ]; then
                continue
            fi
            if [ "$DRY_RUN" -eq 1 ]; then
                echo "  [PLAN] mask system unit: $unit"
            else
                sudo systemctl mask "$unit" && echo "  [MASKED] $unit" || echo "  [WARN] failed to mask: $unit"
            fi
        done < "$sys_mask"
    fi

    if [ -f "$usr_en" ] && systemctl --user list-unit-files >/dev/null 2>&1; then
        while IFS= read -r unit; do
            [ -z "$unit" ] && continue
            [[ "$unit" == *@.* ]] && continue
            state=$(systemctl --user is-enabled "$unit" 2>/dev/null || true)
            if [ "$state" = "enabled" ] || [ "$state" = "static" ] || [ "$state" = "indirect" ]; then
                continue
            fi
            if [ -z "$state" ]; then
                echo "  [SKIP] user unit not installed: $unit"
                continue
            fi
            if [ "$DRY_RUN" -eq 1 ]; then
                echo "  [PLAN] enable user unit: $unit"
            else
                systemctl --user enable "$unit" && echo "  [ENABLED] user:$unit" || echo "  [WARN] failed to enable user:$unit"
            fi
        done < "$usr_en"
    fi
}

if [ "$HOME_ONLY" -eq 1 ]; then
    deploy_home
else
    if [ "$DRY_RUN" -eq 0 ]; then
        sudo -v
    fi
    if [ "$NO_PKGS" -eq 0 ]; then
        install_packages
    fi
    deploy_home
    deploy_system
    apply_services
fi

echo ""
if [ "$BACKUP_USED" -eq 1 ]; then
    echo "Backups saved to: $BACKUP_DIR"
fi
if [ "$DRY_RUN" -eq 1 ]; then
    echo "Dry run complete. No files were modified."
else
    echo "Setup complete."
    if [ "$HOME_ONLY" -eq 0 ]; then
        echo "Manual items: ~/Pictures/wallpapers/wallpaper.png, /etc/fstab (noatime), /etc/kernel/cmdline, Wi-Fi (iwctl), Bluetooth pairing."
    fi
fi
