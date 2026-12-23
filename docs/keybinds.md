# Keybinds & Scripts

`Mod` is `Mod4` (Super / Search key). Keyboard layout is `us` with `altgr-intl`.

## Apps & Session

| Key | Action |
| --- | --- |
| `Mod+Return` | Open terminal (`footclient`) |
| `Mod+d` | App launcher (`rofi`) |
| `Mod+q` | Close window |
| `Mod+v` | Clipboard history (`cliphist` + `rofi`) |
| `Mod+Ctrl+l` | Lock screen (`swaylock`) |
| `Mod+Shift+c` | Reload Sway config |
| `Mod+Shift+e` | Power menu (`power-menu`) |

## Windows & Workspaces

| Key | Action |
| --- | --- |
| `Mod+h/j/k/l` or arrows | Focus window |
| `Mod+Shift+h/j/k/l` or arrows | Move window |
| `Mod+1..6` | Switch workspace |
| `Mod+Shift+1..6` | Move window to workspace |
| `Mod+b` / `Mod+n` | Split horizontal / vertical |
| `Mod+f` | Fullscreen |
| `Mod+s` / `Mod+w` / `Mod+e` | Stacking / tabbed / toggle split |
| `Mod+Shift+space` | Toggle floating |
| `Mod+space` | Switch focus between tiling and floating |
| `Mod+Shift+-` / `Mod+-` | Move to / show scratchpad |
| `Mod+r` | Resize mode (`h/j/k/l` by 20px, `Esc` or `Enter` to exit) |

## Screenshots & Recording

| Key | Action |
| --- | --- |
| `Print` or `Mod+p` | Full screen screenshot to clipboard |
| `Mod+Shift+s` | Area screenshot to clipboard |
| `Mod+Ctrl+s` | Area screenshot to `~/Pictures/screenshots/` |
| `Mod+Shift+g` | Start/stop region GIF capture (`~/Pictures/recordings/`) |
| `Mod+Ctrl+r` | Start/stop full screen 60 FPS MP4 capture (`~/Videos/recordings/`) |

## Custom Toggles & Media

| Key | Action |
| --- | --- |
| `Mod+Shift+r` | Toggle display 60Hz / 40Hz (`hz-toggle`) |
| `Mod+Shift+b` | Toggle Bluetooth and connect/disconnect earbuds (`bt-jlab`) |
| `Mod+y` | Play clipboard URL in `mpv` (`mpv-clip`) |
| `XF86Audio*` | Volume +/-5%, sink mute, mic mute, play/next/prev |
| `XF86MonBrightness*` | Backlight +/-5% |

## Waybar Clicks

- **Network:** open `iwctl` in a floating terminal
- **Volume:** left-click mute, right-click cycle output (`audio-cycle`), scroll +/-5%
- **Backlight:** scroll +/-5%
- **Memory:** open `top` in a floating terminal
- **Bell icon:** toggle Dunst Do Not Disturb
- **Coffee icon:** pause idle lock/suspend
- **REC:** stop active `wf-recorder` session

## Maintenance Commands (`~/.local/bin/maint/`)

- `arch-update`: run `pacman -Syu`, check for `.pacnew`/`.pacsave`, kernel reboot notice, failed units
- `arch-clean`: prune pacman cache (`-rk2`, `-ruk0`), prompt to remove orphans, vacuum journal to 30M, clear thumbnails, run `fstrim`
- `arch-health`: storage, cache sizes, RAM/ZRAM, CPU temp, battery health/cycles, boot time, error count
- `arch-sync`: run `scripts/sync.sh`
- `arch-audit`: write full system + repo snapshot to `~/archbook-audit.md`
- `verify-archbook`: check services, sysctl, TLP, mount options, Wayland/Sway, LibreWolf prefs, boot errors
- `audit-archbook`: diff live dotfiles against repo, list untracked binaries, Bluetooth/audio, open ports
- `sysdump`: dump raw system info to `~/archbook_context.md`
