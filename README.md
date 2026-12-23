# archbook

Arch Linux + Sway configs for daily use on an HP Chromebook x360 11 G2 EE (Google Meep).

Built to keep a 4 GB / 32 GB passive Celeron usable without XWayland, swap stalls, or wasting eMMC space.

![archbook demo](assets/demo.gif)

## Specs

- **Device:** Google Meep (rev3) Chromebook
- **CPU:** Intel Celeron N4000 (2 cores @ 2.60 GHz, passive)
- **GPU:** Intel UHD Graphics 600 (VA-API iHD)
- **RAM:** 4 GB (3.7 GiB + zstd ZRAM)
- **Storage:** 32 GB eMMC (ext4)
- **Display:** 12" 1366x768 (60Hz / 40Hz)

## Stack

`linux-lts`, Sway (no XWayland), Waybar, Foot, Rofi, Dunst, PipeWire, iwd, TLP, thermald, earlyoom.

Packages: [`system/inventory/pkglist-explicit.txt`](system/inventory/pkglist-explicit.txt).
Outside `pacman`: `librewolf` (`media.av1.enabled = false` in `about:config`), `fetch-git`, `ytm-rs`.

## Layout

- `assets/`: README Media (GIFs, screenshots, etc).
- `home/`: dotfiles and `~/.local/bin` scripts
- `system/`: `/etc` configs, `/boot/loader/loader.conf`, package and service lists
- `scripts/`: `setup.sh` and `sync.sh`
- `docs/`: [keybinds & scripts](docs/keybinds.md), [system tuning](docs/tuning.md)

## Before setup

To replace ChromeOS with Linux, follow the [MrChromebox Getting Started Guide](https://docs.mrchromebox.tech/docs/getting-started.html) and install Arch Linux (with or without `archinstall`) at minimal.

## Setup

```bash
git clone [https://github.com/aponteluis/archbook.git](https://github.com/aponteluis/archbook.git) ~/Projects/archbook
cd ~/Projects/archbook
./scripts/setup.sh --dry-run
./scripts/setup.sh
```

Flags:
- `--dry-run`: preview changes without writing files
- `--home`: deploy only `home/` dotfiles and scripts
- `--no-pkgs`: skip `pacman` package installs

Skipped by `setup.sh` (do manually on a fresh install): `/etc/fstab` (`noatime`), `/etc/kernel/cmdline`, and `/boot/*`.

Also not in git: Wi-Fi (`iwctl`), Bluetooth pairings, SSH keys, and wallpaper (`~/Pictures/wallpapers/wallpaper.png`).

## Sync

Pull local changes back into the repo:

```bash
./scripts/sync.sh
```
