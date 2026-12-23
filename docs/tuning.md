# System Tuning Notes

Notes on why the configs in `system/` and `home/` are set the way they are for Google Meep (Celeron N4000, Intel UHD 600, 4 GB RAM, 32 GB eMMC).

## Memory & ZRAM

- `system/etc/systemd/zram-generator.conf`: 1:1 `zstd` ZRAM (`3.7 GiB`), no disk swap.
- `system/etc/sysctl.d/99-archbook-vm.conf`:
  - `vm.swappiness = 180`: prefer compressing anonymous pages into ZRAM over dropping file cache and re-reading from eMMC.
  - `vm.page-cluster = 0`: disable swap readahead since ZRAM has no seek latency.
  - `vm.watermark_boost_factor = 0` and `vm.watermark_scale_factor = 125`: avoid sudden reclaim stalls.
  - `vm.dirty_background_ratio = 5` and `vm.dirty_ratio = 10`: flush writes in smaller batches to reduce eMMC pauses.
- `earlyoom.service`: kills runaway processes before the system freezes under OOM.

## CPU, Thermals & Battery

- `system/etc/tlp.d/01-archbook.conf`:
  - N4000 uses passive `intel_cpufreq` (no HWP/EPP), so `schedutil` is used on AC (`PRF`) and battery (`BAL`), `powersave` on `SAV`.
  - Turbo boost stays enabled on `PRF`/`BAL` and off on `SAV`.
  - `SOUND_POWER_SAVE_ON_PRF=0` and `ON_BAL=0` prevent Gemini Lake SOF audio pops.
  - `DEVICES_TO_DISABLE_ON_STARTUP="bluetooth"` keeps Bluetooth off until toggled with `bt-jlab`.
  - `STOP_CHARGE_THRESH_BAT0=80` caps charging at 80% (`sudo tlp fullcharge` when 100% is needed).
- `system/etc/modules-load.d/coretemp.conf` + `thermald` drop-in: loads `coretemp`, `intel_rapl_msr`, `processor_thermal_device_pci_legacy`, and `int3400_thermal` before `thermald.service` starts.

## Storage (eMMC)

- `/etc/fstab`: `noatime` on `/` to cut unnecessary writes.
- `system/etc/tlp.d/01-archbook.conf`: `kyber` scheduler on `mmcblk0`.
- `system/etc/systemd/journald.conf.d/00-size.conf`: caps journal at `50M` on disk and `30M` in RAM.
- `system/etc/mkinitcpio.conf`: `zstd` with `-1` so initramfs rebuilds stay fast on 2 cores.
- `fstrim.timer` and `paccache.timer` enabled.

## Wayland, Video & Browser

- `xwayland disable` in Sway; Wayland defaults set in `system/etc/environment`.
- `LIBVA_DRIVER_NAME=iHD` for Intel UHD 600 hardware decode (H.264 and VP9; no hardware AV1 decode).
- `home/.config/librewolf/librewolf/librewolf.overrides.cfg`: disables AV1, forces VA-API and WebRender, caps content processes (`dom.ipc.processCount = 2`), and moves cache from eMMC to RAM (`128 MB`).
- `home/.config/mpv/mpv.conf`: `vo=gpu`, `gpu-context=wayland`, `hwdec=vaapi`, `profile=fast`, and `yt-dlp` capped at 720p excluding AV1 (`vcodec!=av01`).
- `home/.local/bin/screen-rec`: uses `h264_vaapi` on `/dev/dri/renderD128`.
- `foot --server` + `footclient` for terminal startup; `imv` and `zathura` as default image/PDF viewers via `mimeapps.list`.
