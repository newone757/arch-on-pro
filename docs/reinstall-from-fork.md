# Reinstall: from the Omarchy Mac fork to official Omarchy for Apple Silicon

Written 2026-12-28 for the MacBook Pro 16" M1 Pro (`j316s`), which runs the
Omarchy MX Mac fork (`omarchy-dev 4.0.0`, `linux-asahi`, GRUB, unencrypted btrfs).

## Why a reinstall

There is no in-place upgrade. `omacom/omarchy-mac` is archived, its migration
tool (PR #690) was never merged, and the official
[Mac support page](https://omarchy.org/manual/mac-support/#coming-from-omarchy-mac)
says: back up, remove the old install, install fresh, restore. This install
keeps running and still gets Arch package updates, but no more Omarchy
updates, so there is no deadline.

What changes on the new install:

| | Now (fork) | After (official) |
|---|---|---|
| Kernel | `linux-asahi` | `linux-aurora` |
| Boot loader | GRUB | Limine |
| Disk | unencrypted btrfs | encrypted at first boot (password, **no recovery key**) |
| Speakers | `asahi-audio` | Aurora's audio stack (`omarchy-mac` pulls it in) |
| Channel | fork's pinned releases | edge by default; switch to stable under _Update > Channel_ |

## 1. What the repo captures, and what only the backup holds

### In the repo (public, restore from git)

- Hyprland: `hyprland.lua`, `bindings.lua`, `input.lua`, `looknfeel.lua`,
  `monitors.lua`, `autostart.lua`, `theme-looks.lua` + `theme-looks/`
- Shell: `omarchy/shell.json`, your plugins `lonnie.monitor`, `lonnie.power`
  and `lonnie.bar` (`lonnie.bar` isn't enabled; the bar is `omarchy.bar`)
- Hooks: `omarchy/hooks/theme-set`, `theme-set.d/velora-glass`
- Themes you made: colours only (`colors.toml`, icons, chromium). Each also has
  its own GitHub repo, which `omarchy-theme-install` uses.
- Scripts in `bin/`, systemd user units, web app launchers and icons,
  EasyEffects presets, system files under `etc/` and `usr/`
- `config/uwsm/env` (Flatpak apps in the launcher), fastfetch, waypaper

### Only in the backup (not in git: private, large, or app data)

| What | Where | Why it matters |
|---|---|---|
| SSH key | `~/.ssh/id_ed25519` | GitHub, the desktop, Unraid |
| Brave profile | `~/.config/BraveSoftware` (~700 MB without caches) | logins, cookies, bookmarks, extensions |
| Keyring | `~/.local/share/keyrings` | Brave's saved passwords are encrypted with it (see restore notes) |
| Wi-Fi networks | `/etc/NetworkManager/system-connections` | 5 saved networks and their passwords |
| Real IPs and hosts | live `desktop-windows-rdp`, `import-stage-sync`, `vm-shared.service` | the repo copies hold placeholders on purpose |
| Wallpapers | `~/Wallpapers` (48 files) | your picker folder |
| Theme backgrounds | `~/.config/omarchy/themes/*` (Hinterlands alone is 276 MB) | the repo keeps only colours |
| Uncommitted work | `~/Projects/pure` (8 changed files, not pushed) | consider committing it before the reinstall |
| Personal files | `Pictures`, `Videos` (11 GB), `Downloads` (6.8 GB), `card-rescue` (5.1 GB), `Documents`, `Work` | |
| App settings | geeqie, BambuStudio (printer presets), Moonlight (paired hosts), xournalpp, EasyEffects state | |
| BambuStudio | `~/Applications/*.AppImage` + `~/.local/bin/bambu-studio` wrapper | x86 app run through muvm + FEX |
| Tool config | `~/.config/mise/config.toml`, `~/.config/gh`, `~/.config/git` | |

Not backed up because it comes back on its own: `~/.cache`, Rust/Go/npm/Dart
caches, mise's installed tools, LazyVim plugins, the FEX x86 rootfs (2.4 GB,
re-fetched), browser caches.

Docker isn't in your user's reach (you're not in the `docker` group), so the
script records images and volumes with sudo in `manifest/docker.txt` but
doesn't copy `/var/lib/docker`. If anything there matters, export it first.

## 2. Apps: which you actually use

Compared against both the fork's defaults and the official 4.5 defaults
(`omarchy-base`, `omarchy-aarch64`, `omarchy-aarch64-apple`), these are the
apps you added. "Last used" comes from each app's own settings and history
files. A file read on Dec 2 tells nothing (that update re-read every file).

| App | Evidence | Suggestion |
|---|---|---|
| Brave | profile written today | reinstall (Omarchy offers it) |
| Claude desktop (`claude-desktop-extra`) | data written today | reinstall |
| Tailscale | used today | reinstall (Omarchy offers it); `tailscale up` |
| sshfs | `vm-shared.service` mounts the desktop | reinstall |
| EasyEffects + `calf`, `mda.lv2` | settings Oct 30, preset in repo | reinstall, but re-check against Aurora's speaker DSP first |
| Moonlight | settings Nov 12, binding and window rules in config | reinstall |
| titdb | daemon ran Dec 8 | reinstall, re-check (see restore notes) |
| geeqie + `miniaturo-git` (RAW thumbnails) | settings Sep 16 | probably keep (photo workflow) |
| BambuStudio (AppImage, FEX, muvm) | settings Sep 16 | keep if you still print |
| xournalpp | Sep 16 | your call |
| waypaper | Aug 21 | optional: 4.5 has its own background picker |
| LocalSend | data Aug 21 (rebuilt in the Nov update) | probably drop |
| kdenlive | never configured | drop |
| obsidian, opencode, herdr, imv, aether | config untouched since August | probably drop |
| cliamp, android-tools, powertop, duf, freerdp | no sign of use | only if you know you need them |

Not needed on the new install: `grub`, `linux-asahi*`, `m1n1`, `uboot-asahi`,
`asahi-*`, `omarchy-dev`, `omarchy-settings-dev`, `omarchy-keyring`, `iwd`,
`netctl`, `dhcpcd`, `sudo`/`nano`/`which`/`openssh` (base), `papirus-*`.

The full lists are in the backup's `manifest/` (`pacman-explicit.txt`,
`pacman-foreign-aur.txt`).

## 3. Before you start

1. **Ask in the Omarchy Discord first.** The installer's _Remove Omarchy_
   recognises an install with four partitions (stub, EFI, Linux boot, Linux
   root). This one came from the Asahi Alarm installer and has three (stub
   `disk0s3`, EFI `disk0s4`, root `disk0s5`, no separate boot partition), so
   removal may refuse it. If it does, it changes nothing. Ask before deleting
   partitions by hand.
2. Commit and push `~/Projects/pure`, or accept that it lives only in the backup.
3. Check macOS is 15 Sequoia or later (the installer needs it), and back up
   macOS with Time Machine. Removing and installing both resize its disk.
4. Plan the size: the installer takes space by shrinking macOS. Right now
   macOS has 186 GB and this install 738 GB; removal gives that back to macOS
   first, then the installer carves the new one out.
5. Have the 140 W brick plugged in. The install downloads several GB.
6. Have this file open on your phone: steps 5–7 happen in macOS and Recovery.

## 4. Back up

The backup goes to node804 (Unraid, `root@10.0.1.10`, the `backups` share).
It's about 4.8 GB before compression: settings, keys and app data, plus
`Projects`, `Pictures`, `Wallpapers`, `Documents` and `Work`. Videos,
Downloads, `card-rescue`, `Applications` and `~/go` are left out on purpose.

```bash
bin/reinstall-backup --dry-run root@10.0.1.10:/mnt/user/backups   # sizes, checks
bin/reinstall-backup root@10.0.1.10:/mnt/user/backups             # the backup, asks for sudo once
```

It also takes a local folder (an external drive, not FAT32) instead.

It writes `mbp-reinstall-<date>/` with `home.tar.zst`, `system.tar.zst`,
`manifest/` and `SHA256SUMS`. node804 checks the checksums and the archives
itself, and the script warns about repos with work that exists only on this
Mac. To look inside from node804:

```bash
zstd -dc home.tar.zst | tar -tf - | grep -E 'id_ed25519|bindings.lua'
```

The archives hold your SSH key, browser logins and Wi-Fi passwords. The
folder is readable by root only on node804, but if the `backups` share is
exported over SMB, check who can reach it. Delete the folder when the restore
is done.

On the new install, fetch it with
`scp -r root@10.0.1.10:/mnt/user/backups/mbp-reinstall-<date> ~/`. That needs
SSH access to node804, so restore `~/.ssh` from the archive first or log in
with node804's root password once.

## 5. Remove and install (in macOS)

1. Shut down, hold the power button until the startup options appear, choose macOS.
2. `brew install omacom/mac/omarchy`, or download the installer from omarchy.org.
3. _Installation > Remove Omarchy_. It shows what it deletes and returns the
   space to macOS. If it says it doesn't recognise the install, stop and ask in
   Discord (see 3.1).
4. Install. Pick the size (it suggests one and leaves macOS about 38 GB free).
5. Finish in Recovery as the installer explains, then pick the disk password
   on first boot. Write it down somewhere safe: there's no recovery key.

## 6. Restore, in this order

Follow the manual's advice: bring settings back a piece at a time; don't copy
`~/.config` over the new defaults.

### 6.1 Get the backup and the repo

Your SSH key is inside the backup, so the first fetch logs in to node804
with its root password:

```bash
mkdir -p ~/restore && cd ~/restore
scp -r root@10.0.1.10:/mnt/user/backups/mbp-reinstall-<date> .
tar --zstd -xpf mbp-reinstall-*/home.tar.zst   # unpacks into ~/restore, not ~
```

Then copy things into `~` from `~/restore` as you go.

- SSH: `cp -a ~/restore/.ssh ~/` (modes are kept), then `ssh -T git@github.com`.
- `git clone git@github.com:newone757/arch-on-pro.git ~/Projects/arch-on-pro`
- `gh auth login` and `tailscale up` (logging in again is simpler than restoring state).
- Wi-Fi: rejoin by hand, or `sudo tar --zstd -xpf system.tar.zst -C / etc/NetworkManager/system-connections`
  then `sudo systemctl restart NetworkManager`.

### 6.2 Personal files

`Pictures`, `Videos`, `Downloads`, `Documents`, `Work`, `card-rescue`,
`Projects`, `Wallpapers`, `Applications`: move them across whole.

### 6.3 Brave

Install Brave, start it once, quit it, then replace `~/.config/BraveSoftware`
with the backup. Saved passwords are encrypted with a key in the GNOME
keyring (`~/.local/share/keyrings`). Restore that folder too and log in with
the **same user password** as now so it unlocks. Otherwise bookmarks, cookies
and extensions come back, but saved passwords don't. Export passwords from
`brave://password-manager/settings` before the reinstall as a fallback.

### 6.4 Hyprland and the shell

Compare each of your Lua files with the new defaults before replacing them
(`diff ~/Projects/arch-on-pro/config/hypr/bindings.lua ~/.config/hypr/bindings.lua`):

- `hyprland.lua`: keep your `require("hypr.theme-looks")` line and the
  Moonlight window rules, on top of whatever the new file loads.
- `input.lua`: **gestures clash.** The official defaults use 3 fingers
  left/right for workspaces, 3 up for the AI console, 3 down for the menu,
  4 left/right to move a window, 4 down for fullscreen. Yours use 3 fingers for
  browser tabs and 4 for workspaces and Mirador. Hyprland won't take two
  gestures on the same fingers and direction, so unset the defaults first
  (`hl.gesture({ fingers = 3, direction = "up", action = "unset" })`) or set
  `omarchy_default_gestures = false` near the top of `hyprland.lua`.
- `looknfeel.lua`, `monitors.lua`, `bindings.lua`, `autostart.lua`: copy, then
  `hyprctl configerrors` until it prints nothing.
- Copy `theme-looks.lua` and `theme-looks/`, `scripts/`.
- Plugins: `omarchy plugin add https://github.com/sanjyay/Mirador --enable`,
  `omarchy plugin add https://github.com/fross100/omaplug --enable`, copy
  `lonnie.monitor` and `lonnie.power` into `~/.config/omarchy/plugins/`, then
  merge your `shell.json` bar layout into the new one.
- Hooks: copy `hooks/theme-set` and `hooks/theme-set.d/velora-glass` (the
  official hook runner still runs both), plus `bin/omarchy-icons-apply-color`
  into `~/.local/bin`.
- `config/uwsm/env` (Flatpak apps in the launcher): only if you install Flatpaks.

### 6.5 Themes and backgrounds

Your themes: `omarchy-theme-install` each GitHub repo listed in the README.
Then compare with the backup's `~/.config/omarchy/themes/<name>/`. If a repo
lacks backgrounds the local copy has, copy the theme folder from the backup.
Third-party themes: reinstall from the URLs in `manifest/theme-origins.txt`.
Current theme: `manifest/current-theme.txt` (Hinterlands).

For your own wallpapers, the 4.5 way is `~/.config/omarchy/backgrounds/<theme>/`,
which feeds Super + Ctrl + W. Or keep `~/Wallpapers` with waypaper and
`bin/omarchy-bg-switcher-full` as now.

### 6.6 Apps and launchers

Reinstall from section 2. Then copy the web app launchers and icons from
`local/share/applications/`, the EasyEffects presets, and the settings folders
for the apps you kept (geeqie, BambuStudio, Moonlight, xournalpp) from the
backup. Restore scripts into `~/.local/bin` from the backup, not the repo, for
the three that carry real IPs. For BambuStudio, install `muvm` and `FEX-Emu`
and re-fetch the Ubuntu rootfs the wrapper expects (`FEXRootFSFetcher`).

### 6.7 Hardware tweaks: re-check each, don't copy blindly

These were written for `linux-asahi` and GRUB. The new install has a different
kernel, boot loader and audio stack.

| Tweak | Repo files | On the new install |
|---|---|---|
| Fn row media keys | `etc/modprobe.d/hid_apple.conf`, GRUB cmdline `hid_apple.fnmode=1` | The manual says Apple Silicon Macs keep their own setting. Test first, add only if needed. |
| Notch area | GRUB cmdline `appledrm.show_notch=1` | GRUB is gone. If you want the notch row, add it to the Limine command line. Check `cat /proc/cmdline` for what's there now. |
| Speaker tuning | `setup-asahi-audio-tune`, `usr/share/asahi-audio/j316/graph.json`, pacman hook | Targets `asahi-audio`'s paths, which won't exist. Listen to the stock Aurora tuning first. |
| Auto-brightness | `setup-auto-brightness`, `auto-brightness` service | Needs the light sensor (`iio-sensor-proxy`). Check `monitor-sensor` sees it on Aurora. |
| Palm rejection (titdb) | `setup-titdb`, uinput rules and override | Should work as before (AUR + uinput). Check the device path in the override. |
| Gesture daemon | `super-scroll-dispatch` | Hardcodes `/dev/input/event4`. Your 3-finger tab gestures moved to `input.lua`, so you may not need it at all. |
| Charge limit | `/etc/udev/macsmc-battery.conf` (80%) | Set the limit again; check whether Omarchy offers it in the menu first. |
| Hide macOS partitions | `etc/udev/rules.d/99-hide-macos-partitions.rules` | Copy, then reload udev rules. |
| SD card reader | `99-cardreader-unstop.rules`, `bin/cardreader-unstop` | Copy if the reader still needs it. |
| zram | `/etc/sysctl.d/99-zram.conf` | Official sets up zram itself. Drop. |

### 6.8 Services

Re-enable your user services once their scripts are in place:
`auto-brightness`, `super-scroll-dispatch` (if still wanted), `vm-shared`,
`import-stage-sync.timer`. System: `titdb`, `tailscaled`.
`manifest/units-*-enabled.txt` lists everything that was on.

## 7. Afterwards

- Switch to the stable channel if you don't want edge.
- Run the repo's README steps only for what you kept, and update the README:
  GRUB, `asahi-audio` and the 3.x `.conf` and waybar files no longer apply.
- Wipe the backup drive once everything works.
