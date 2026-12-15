# archbook

Arch Linux + Sway dotfiles and system configs for a Google Meep Chromebook.

## Specs

- **Device:** Google Meep (rev3) Chromebook
- **CPU:** Intel Celeron N4000 (2 cores @ 2.60 GHz)
- **GPU:** Intel UHD Graphics 600
- **RAM:** 4 GB (3.7 GiB + zstd ZRAM)
- **Storage:** 32 GB eMMC (ext4)
- **Display:** 12" 1366x768 (60Hz / 40Hz)

## Stack

`linux-lts`, Sway (no XWayland), Waybar, Foot, Rofi, Dunst, PipeWire, iwd, TLP, thermald, earlyoom.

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

`/etc/fstab`, `/etc/kernel/cmdline`, and `/boot/*` are skipped by `setup.sh` and must be configured manually on a fresh install.

## Sync

Pull local changes back into the repo:

```bash
./scripts/sync.sh
```
