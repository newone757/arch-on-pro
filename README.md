# arch-on-pro

Arch Linux dotfiles for MacBook Pro (Apple Silicon), running [Omarchy](https://omarchy.org/) (Hyprland + Wayland).

Starting from scratch? See [docs/armarchy-m1-install-guide.md](docs/armarchy-m1-install-guide.md) for getting Arch onto Apple Silicon in the first place.

Moving to the official Omarchy for Apple Silicon? See [docs/reinstall-from-fork.md](docs/reinstall-from-fork.md): what to back up, `bin/reinstall-backup`, and the restore order.

---

## What's here

```
bin/
├── auto-brightness         # ALS auto-brightness daemon (see setup-auto-brightness)
├── setup-auto-brightness   # Installs auto-brightness + systemd service
├── setup-asahi-audio-tune  # Applies custom speaker tuning + pacman hook
├── setup-brave             # Automates fresh Brave install setup
├── setup-easyeffects       # Installs EasyEffects + plugins and deploys preset
├── setup-titdb             # Installs TITDB palm/edge rejection daemon
├── omarchy-icons-apply-color  # Recolors OmarchyIcons folder SVGs
└── lazydocker-themed-launch   # Docker TUI launcher with theme colours (see below)

usr/share/asahi-audio/j316/
└── graph.json              # Tuned speaker DSP (Bankstown bass amt reduced)

usr/local/bin/
└── lazydocker-themed       # Root-owned side of the themed Docker TUI (install with sudo)

etc/
├── modprobe.d/
│   └── hid_apple.conf               # fnmode=1: media keys default, fn for F-keys
│                                    #   (needs `mkinitcpio -P` — see Hardware notes)
├── modules-load.d/
│   └── uinput.conf                  # Load uinput module at boot (required by titdb)
├── pacman.d/hooks/
│   └── asahi-audio-tune.hook        # Re-applies tuning after asahi-audio upgrades
├── systemd/system/titdb.service.d/
│   └── override.conf                # Pins device path + flex mode for titdb
└── udev/rules.d/
    ├── 99-hide-macos-partitions.rules
    └── 99-uinput.rules              # Grants uinput group access to /dev/uinput

config/
├── hypr/
│   ├── hyprland.conf       # Source order, env vars, lid switch suspend
│   ├── bindings.conf       # App launchers, window management, custom keybinds
│   ├── input.conf          # Trackpad settings and 3/4-finger gestures
│   ├── looknfeel.conf      # Gaps, borders, animations, scrolling layout config
│   ├── monitors.conf       # Display scale (2x) and VRR — tuned for 16" retina
│   ├── theme-looks.lua     # Loads theme-looks/<active theme>.lua (see below)
│   ├── theme-looks/        # Hand-written Hyprland looks for git-installed themes
│   └── scripts/            # Gesture scripts for scrolling layout navigation
├── systemd/user/
│   ├── auto-brightness.service          # Systemd user service for ALS auto-brightness
│   └── super-scroll-dispatch.service    # Systemd user service for the gesture daemon
├── omarchy/
│   ├── hooks/theme-set     # Syncs theme files and reloads Hyprland after theme change
│   ├── hooks/theme-set.d/velora-glass  # Velora only: glass foot + readable bar popups
│   ├── themed/lazydocker.yml.tpl       # Per-theme lazydocker colours (Omarchy template)
│   └── branding/about.txt  # Custom ASCII logo for fastfetch
├── fastfetch/
│   └── config.jsonc        # System info layout with hardware/software/uptime sections
├── waypaper/
│   └── config.ini          # Wallpaper picker config (backend: swaybg, folder: ~/Wallpapers)
└── waybar/                 # Status bar layout and styles

local/share/easyeffects/output/
├── MBP 16 M1.json          # Custom preset for MacBook Pro 16" M1 (default)
├── Perfect EQ.json         # Community Perfect EQ preset
└── Laptop.json             # Community Laptop preset

local/share/applications/
├── Docker.desktop          # Docker entry pointed at lazydocker-themed-launch
├── Lightroom CC.desktop    # Webapp shortcut (shows in Walker launcher)
├── HA Fusion.desktop      # Webapp for the HA-Fusion dashboard on Unraid (10.0.1.10:5050)
└── icons/
    └── Lightroom CC.png    # 128x128 icon for the above

local/share/icons/hicolor/256x256/apps/
└── ha-fusion.png           # HA Fusion icon (newer omarchy-webapp-install stores icons here)

docs/
└── armarchy-m1-install-guide.md
```

---

## What's changed from Omarchy defaults

**Display scaling** — `monitors.conf` uses 2x scaling (`monitor=,preferred,auto,2`) with `GDK_SCALE=2` for the 16" retina display. Integer 2x gives sharper rendering than fractional scaling.

**Hyprland 0.55.x fixes** — the default `looknfeel.conf` references two options removed in newer Hyprland (`col.border_locked_* = -1` and `dwindle { pseudotile }`). The default is replaced here with a user-owned version that drops both.

**Theme hook** — `config/omarchy/hooks/theme-set` copies `waybar.css` and the theme's Hyprland conf into stable files so switching wallpapers with Aether doesn't clobber your theme colors. It also ensures Hyprland reloads *after* those files are written, fixing a timing bug in the default flow where the reload fires before the hook runs.

**Trackpad palm/edge rejection (titdb)** — the MacBook trackpad is large enough that thumbs and palm edges routinely fire accidental taps and cursor jumps. [TITDB](https://github.com/tascvh/trackpad-is-too-damn-big) runs as a system daemon, grabs the hardware device, and re-emits a virtual device with the edges dead-zoned. Flex mode is used so you can still slide into the edge from the active area and multitouch gestures work across the full pad. Runs as a systemd service at boot. See `setup-titdb` for install instructions.

**disable_while_typing** — `input.conf` enables Hyprland's built-in trackpad suppression while keys are held. Pairs with titdb for belt-and-suspenders coverage.

**Gesture daemon (super-scroll-dispatch)** — a Python evdev daemon that reads raw multitouch events and dispatches Hyprland actions for gestures Hyprland can't handle natively. Runs as a systemd user service (`systemctl --user enable --now super-scroll-dispatch`). The trackpad device is hardcoded to `/dev/input/event4` in the script — if gestures stop working after a reboot, check `libinput list-devices` and update `TRACKPAD_DEV` if the path changed.

Gestures handled by the daemon:
- **2-finger horizontal (Nautilus)** → back/forward (`Alt+Left/Right`)
- **2-finger pinch (Nautilus)** → zoom (`Ctrl+=/−`)
- **3-finger vertical (right half of pad)** → resize current column (`colresize ±0.05`); up = wider, down = narrower
- **3-finger horizontal (anywhere)** → browser tab next/prev (`Ctrl+Tab` / `Ctrl+Shift+Tab`)
- **3-finger vertical (left half of pad)** → browser tab close/new (`Ctrl+W` / `Ctrl+T`)
- **4-finger horizontal** → navigate columns in scrolling layout (or `cyclenext` otherwise)

Omarchy 4 (`input.lua`) now does the 4-finger gestures natively with `hl.gesture`:
- **4-finger left/right** → switch workspace, matching the horizontal bar indicators.
- **4-finger up/down** → `scroll_move`: drags the scrolling layout's columns with the fingers, niri-style, snapping to a column on release (`scale = 2.5`). Does nothing in dwindle.
- **4-finger pinch in/out** → summon/hide Mirador. (A 4-finger *tap* isn't possible: libinput only reports 1–3 finger taps.)
- **3-finger left/right/up/down** → browser tab next/prev/close/new.

**Workspace animations** — `looknfeel.lua` re-enables the workspace animation as a horizontal `slide` (speed 8), matching the 4-finger left/right gesture.

**Keybinding changes** — `Super+W` unbound from Typora and rebound to `omarchy-toggle-waybar` (hide/show the status bar). Theme menu moved from `Super+Shift+Ctrl+Space` to `Super+Shift+Space`. `Super+Shift+W` retains Typora.

**Super+copy/paste/cut fix** — after a Hyprland update, `sendshortcut` silently does nothing without an explicit `activewindow` target. Super+C/V/X are overridden in `bindings.conf` with the corrected syntax.

**Function row fix** — by default on this hardware the function row acts as F1-F12, requiring `fn` for media/brightness/volume keys. `etc/modprobe.d/hid_apple.conf` sets `fnmode=1` to flip this (1 = `fkeyslast`, media primary; 2 = `fkeysfirst`, F-keys primary).

Copying the file is **not** enough to survive a reboot. Omarchy ships `/etc/mkinitcpio.conf.d/apple_hid_modules.conf`, which appends `hid_apple` to `MODULES=`, so the module loads inside the initramfs using the copy of `/etc/modprobe.d/` that was baked in at build time — a stale initramfs silently wins over the file on disk. Full install:

```bash
sudo cp etc/modprobe.d/hid_apple.conf /etc/modprobe.d/
echo 1 | sudo tee /sys/module/hid_apple/parameters/fnmode   # apply live
sudo mkinitcpio -P                                          # rebake into the initramfs
```

`hid_apple.fnmode=1` is also set on the kernel command line (see **Notch support** below for the `/etc/default/grub` workflow) as a backstop that applies at module-load time regardless of initramfs state. Because a cmdline param overrides `modprobe.d` for a module loaded this way, changing the fn behaviour later means editing the grub line, not just the conf file.

**Notch support** — enables the full panel height including the notch area. Add `appledrm.show_notch=1` to `GRUB_CMDLINE_LINUX_DEFAULT` in `/etc/default/grub` (which also carries `hid_apple.fnmode=1`), then run `sudo grub-mkconfig -o /boot/grub/grub.cfg` and reboot. The waybar height is set to 33px to align with the notch on the 16" display at 2x scaling.

**Hide macOS partitions from Nautilus** — `etc/udev/rules.d/99-hide-macos-partitions.rules` hides the APFS partitions (macOS system, data, recovery, and update volumes) from the Nautilus sidebar. Copy it to `/etc/udev/rules.d/` and apply with `sudo udevadm control --reload-rules && sudo udevadm trigger`. To unhide them, delete the file and reload: `sudo rm /etc/udev/rules.d/99-hide-macos-partitions.rules && sudo udevadm control --reload-rules && sudo udevadm trigger`.

**Super+Shift+S screenshot** — adds a Windows 11-style screenshot shortcut. Smart mode: click a window to capture it, or drag to select a region. Opens in Satty for annotation and copies to clipboard.

**Waybar pill margins** — side margins reduced from 14px to 6px (matching the 4px top gap) so the pills sit closer to the display's curved corners. Window `gaps_out` set to 6px to align window edges with the pill edges.

**Battery tooltip** — hovering the battery icon shows estimated time remaining (or time to full when charging), draw in watts, and capacity percentage.

**Speaker tuning** — `asahi-audio` is installed and provides the j316 DSP pipeline, but the default Bankstown bass enhancement (`amt: 1.8`) is too aggressive on this hardware. `usr/share/asahi-audio/j316/graph.json` reduces it to `1.0` for tighter, less muddy low end. A pacman hook keeps the tuning in place after `asahi-audio` upgrades.

**Fastfetch branding** — `branding/about.txt` uses the built-in Arch Linux ASCII logo (two-tone red/blue) with block-style "ARM" text beneath it, replacing the default Omarchy logo.

**Waypaper** — GUI wallpaper picker (`yay -S waypaper`). Omarchy 4.0 note: no compositor-level backend (swaybg/swww/hyprpaper) is installed or needed — Quickshell paints the background itself — so `backend = none`. The `post_command` calls `omarchy-theme-bg-set "$wallpaper"`, the 4.0 helper that updates `~/.local/state/omarchy/current/background` (moved from `~/.config/omarchy/current/background` in 3.5.1 — both Quickshell's background plugin and its lock screen read this new path) and pushes the change to the live shell over IPC so it applies instantly. Wallpaper folder `~/Wallpapers`, 3-column grid. Scroll speed boosted via `scroll_touchpad 0.4` in `input.conf`.

**Hyprland looks for git-installed themes** — Omarchy refuses to run Lua that a theme installed from a git repo ships (a repo could push code that runs on every Hyprland load), so those themes silently lose their borders, gaps, rounding, shadows, animations and blur. `config/hypr/theme-looks/<theme>.lua` holds a hand-written copy of the settings for Velora, Last Horizon, Saga (same look as Last Horizon), Turbonite and Greek Noir; `config/hypr/theme-looks.lua`, required from `hyprland.lua` right after Omarchy's defaults, loads the one for the active theme. Personal overrides in `hypr/*.lua` load later and still win. To cover another git theme, read its `hyprland.lua` and write the equivalent settings into a new `theme-looks/<name>.lua` — don't copy the file blindly.

**Velora glass** — Velora is the only theme built around blur. Besides its blur and shell layer rules (in `theme-looks/velora.lua`), `hooks/theme-set.d/velora-glass` runs on every theme switch and, only when the new theme is Velora:
- gives foot the bar's glass: `alpha=0.52` (only the background, text stays opaque) and `blur=yes` — foot must request blur itself via ext-background-effect, or Hyprland leaves its background sharp. Terminal windows themselves stay at full opacity.
- raises the bar popup / tray menu tint from 0.52 to 0.70 for readable small text.
It patches the generated files in `~/.local/state/omarchy/current/theme/` rather than `~/.config/omarchy/shell.toml`, so other themes keep their own solid popups and solid terminals. New foot windows pick it up; existing ones don't.

**Themed lazydocker** — Omarchy themes btop but not lazydocker, which falls back to bold white borders and a solid ANSI-blue selection. `config/omarchy/themed/lazydocker.yml.tpl` is an Omarchy template rendered per theme (accent for the active border, muted for the rest, like btop). The catch: this machine isn't in the `docker` group (see the Docker note under Remote desktop), so Omarchy runs lazydocker as **root** via pkexec and it reads root's config. Pointing root at a user-editable lazydocker config would let anything running as you add `customCommands` that root executes, so instead:
- `bin/lazydocker-themed-launch` (in `~/.local/bin`) does what `omarchy-launch-docker-tui` does, but the pkexec path runs the root-owned `/usr/local/bin/lazydocker-themed`.
- That helper reads only the four colour values from the active theme's rendered `lazydocker.yml`, accepts them only as plain `#rrggbb`, writes a fresh root-owned config, and starts lazydocker. The password prompt stays, as it should.
- Every way in uses the launcher: Super+Shift+D (`bindings.lua`), the Docker entry in the menu (`local/share/applications/Docker.desktop`), and a `lazydocker` alias in `~/.bashrc`.

---

## Applying these configs

```bash
git clone https://github.com/newone757/arch-on-pro.git
cd arch-on-pro
```

Symlink or copy what you need into `~/.config/`. Copy `local/` into `~/.local/`. The scripts need to be executable:

```bash
chmod +x config/hypr/scripts/*
chmod +x config/omarchy/hooks/theme-set
```

`bin/omarchy-icons-apply-color` needs to be on `PATH` — the `theme-set` hook
calls it by bare name. Copy it to `~/.local/bin/`:

```bash
mkdir -p ~/.local/bin
cp bin/omarchy-icons-apply-color ~/.local/bin/
chmod +x ~/.local/bin/omarchy-icons-apply-color
```

Themed lazydocker (see **Themed lazydocker** above). The root helper must be
root-owned so nothing running as you can change what root runs; the alias
covers typing `lazydocker` in a terminal:

```bash
cp bin/lazydocker-themed-launch ~/.local/bin/ && chmod +x ~/.local/bin/lazydocker-themed-launch
sudo install -o root -g root -m 755 usr/local/bin/lazydocker-themed /usr/local/bin/lazydocker-themed
mkdir -p ~/.config/omarchy/themed ~/.config/lazydocker
cp config/omarchy/themed/lazydocker.yml.tpl ~/.config/omarchy/themed/
ln -sf ~/.local/state/omarchy/current/theme/lazydocker.yml ~/.config/lazydocker/config.yml
echo 'alias lazydocker="$HOME/.local/bin/lazydocker-themed-launch"' >> ~/.bashrc
omarchy theme set "$(cat ~/.local/state/omarchy/current/theme.name)"   # renders the template
```

`config/omarchy/hooks/theme-set.d/velora-glass` goes in `~/.config/omarchy/hooks/theme-set.d/`
(executable); `config/hypr/theme-looks.lua` and `config/hypr/theme-looks/` go in `~/.config/hypr/`.

`bin/omarchy-bg-switcher-full` also needs copying to `~/.local/bin/` — the
`SUPER+CTRL+SPACE` background-switcher keybind (`config/hypr/bindings.lua`)
calls it by bare name. It's the stock `omarchy-theme-bg-switcher` picker
extended to also browse `~/Wallpapers` after the active theme's own
backgrounds, instead of being scoped to just the theme:

```bash
cp bin/omarchy-bg-switcher-full ~/.local/bin/
chmod +x ~/.local/bin/omarchy-bg-switcher-full
```

**Third-party shell plugins** (not vendored in this repo — each has its own
upstream git repo, installed via `omarchy plugin add`):

- **[Mirador](https://github.com/sanjyay/Mirador)** — workspace overview
  panel. `config/omarchy/shell.json`'s top-level `plugins` array enables it;
  `config/hypr/input.lua` binds 4-finger swipe up/down to summon/hide it
  (`omarchy-shell shell summon mirador '{}'` / `... hide mirador`), and
  `config/hypr/bindings.lua` also binds `SHIFT+TAB` to toggle it.
  ```bash
  omarchy plugin add https://github.com/sanjyay/Mirador --enable
  ```
- **[omaplug](https://github.com/fross100/omaplug)** — plugin manager bar
  widget (browse/install/update/remove plugins from the bar). Has a known
  bug re-enabling bar-widget-kind plugins from its own UI — see
  `docs/omaplug-bar-widget-reenable-bug.md`. Use the official
  `omarchy plugin enable/disable <id>` CLI for bar widgets specifically.
  ```bash
  omarchy plugin add https://github.com/fross100/omaplug --enable
  ```

**EasyEffects** (PipeWire system-wide EQ and dynamics for MacBook speakers):

```bash
./bin/setup-easyeffects
```

Installs `easyeffects`, `calf` (bass enhancer, exciter), and `mda.lv2` (bass loudness), then deploys the `MBP 16 M1` preset to `~/.local/share/easyeffects/output/`. Open EasyEffects, click the star icon, and load **MBP 16 M1**. The preset runs a 7-stage chain: Gate → Compressor → Multiband Compressor → Bass Loudness → Bass Enhancer → Equalizer (10-band, tuned for the 16" speakers) → Limiter. EasyEffects is set to autostart on login.

**Speaker tuning** (reduced bass enhancement for less muddy sound):

```bash
./bin/setup-asahi-audio-tune
```

Copies the tuned DSP config to `/etc/asahi-audio/j316/` and `/usr/share/asahi-audio/j316/`, installs a pacman hook to re-apply after `asahi-audio` upgrades, and restarts WirePlumber.

**Auto-brightness** (ambient light sensor → display brightness):

```bash
./bin/setup-auto-brightness
```

Installs `iio-sensor-proxy`, drops the script into `~/.local/bin/`, and enables the systemd user service. Requires the `aop_als` kernel module (included in Asahi 6.19+).

**Trackpad palm/edge rejection** (suppresses accidental cursor jumps from large trackpad):

```bash
./bin/setup-titdb
```

Installs `titdb-git` from AUR, sets up the `uinput` group and udev rule, loads the `uinput` kernel module at boot, and enables the `titdb` systemd service. Runs in flex mode with left/right edges dead-zoned 10% and bottom 15%. To tune: edit `/etc/systemd/system/titdb.service.d/override.conf` and run `sudo systemctl restart titdb`.

**Desktop Windows VM over RDP** — `bin/desktop-windows-rdp`. Broke on the desktop's Omarchy 3.5.1 → 4.0
upgrade; three separate causes, all fixed in the script:

1. **Ports moved to loopback.** 4.0 publishes the container as `127.0.0.1:3389:3389`, so `DESKTOP_IP:3389`
   is no longer reachable from this machine. It is not configurable — the binding is a literal in the
   heredoc in `omarchy-windows-vm`'s `__priv_write_compose`, which only accepts
   `RAM/CORES/DISK/USERNAME/PASSWORD/TZ/STORAGE/SHARED`. The script now forwards a free local port to the
   desktop's own `127.0.0.1:3389` over SSH instead of hand-editing the root-owned compose (which
   `omarchy-windows-vm install` would silently revert). `RDP_DIRECT=1` restores the old direct dial.
   Cost: `ssh -L` is TCP-only, so RDP's optional UDP transport is gone; `/gfx:AVC444` runs over TCP
   regardless, so picture quality is unchanged.
2. **The compose moved.** `~/.config/windows/docker-compose.yml` → `/var/lib/omarchy/windows/docker-compose.yml`,
   `0640 root:docker`. Deliberate: a user-writable compose consumed by a root `docker compose up` was a
   file-swap path to root. Only `credentials` and `krb5.conf` remain in `~/.config/windows/`.
3. **The user is no longer in the `docker` group.** 4.0 leaves it empty by default and gates Docker behind
   a polkit prompt — which is why launching the VM (and the Docker TUI) now asks for a password on the
   desktop, and why autostart over SSH fails: `pkexec` needs an interactive polkit agent on the desktop's
   own session and cannot be answered remotely.

For (3), **do not** use `omarchy-setup-security-sudoless-docker`. It works, but the `docker` group is
root-equivalent — anything running as you can then `docker run -v /:/host alpine` and own the machine with
no prompt. The desktop has a scoped polkit rule instead (2026-11-02, in the desktop dotfiles at
`system/desktop/etc/polkit-1/rules.d/49-omarchy-windows-vm.rules`). It allows exactly
`pkexec /usr/bin/omarchy-windows-vm __priv up_wait|status|down` for `lonnie`, with no prompt and no
session check, so it should also answer over SSH (not yet tested from here). Since Omarchy 4.0.4
`__priv` identifies its caller only through `PKEXEC_UID`, which pkexec sets itself, so the stock
ownership checks still run against your own account. Check it from here:

```bash
ssh lonnie@DESKTOP_IP pkexec /usr/bin/omarchy-windows-vm __priv status   # prints running/stopped, no prompt
```

Three exact command lines, no wildcards. It grants start/stop/status of that one container and nothing
else — notably **not** `__priv write_compose` (so the compose stays root-owned and its bind mounts cannot
be repointed) and **not** `__priv remove`. `sudo docker` still prompts.

It replaces the earlier sudo shim (`/usr/local/libexec/omarchy-windows-vm-priv` plus
`/etc/sudoers.d/omarchy-windows-vm-shim`), which did not survive the desktop's reinstall.
To use a shim again, set `RDP_PRIV_CMD="sudo -n /usr/local/libexec/omarchy-windows-vm-priv"`.

The script calls `__priv up_wait` rather than `docker-compose up -d` on purpose: `up_wait` runs
`assert_mounts_safe` as root first, which refuses to start if `~/.windows` or `~/Windows` is a symlink or
resolves through one. We own those directories, so without that guard a planted symlink would redirect a
*root* bind-mount — host `/` included — into the guest. It also waits for the guest's own "windows started
successfully" line under the same single elevation. A sudoless-Docker fallback is kept for the case where
the group is enabled anyway.

Don't extend the same treatment to `lazydocker` (Super + Shift + D): a passwordless-root lazydocker can
launch arbitrary containers, so it is the docker group with extra steps. That prompt should stay.

**Windows 11 ARM VM** (dockurr/windows via Docker, connects over RDP) — **NOT IN USE.**
Superseded by remoting into the desktop PC's existing Windows VM, which is far better hardware for it
(see `bin/desktop-windows-rdp`). The launcher `windows-vm.desktop` was removed from this repo so a fresh
restore does not install a menu entry for `omarchy-windows-vm`, a command that is not present on this
machine. **Everything below is kept deliberately** in case a local VM is wanted again — recreate the
`.desktop` from the Exec line documented here if so:

```
Exec=uwsm app -- omarchy-launch-or-focus "Windows VM" "omarchy-windows-vm launch"
```

If rebuilding it, note the sizing lesson: the old compose used `RAM_SIZE: 6G` / `CPU_CORES: 6` on a
16GB/10-core machine, which hard-froze the host. Use **4G RAM / 4 cores** and pin to the performance
cores with `cpuset: "2-5"` (cpu0-1 are the 2064MHz efficiency cores). Local VM would be Lightroom CC
only — Lightroom Classic has no ARM64 build.


```bash
omarchy-windows-vm install
```

Installs `freerdp` and `openbsd-netcat`, writes `~/.config/windows/docker-compose.yml`, and starts the unattended Windows 11 ARM install (20–40 min, monitor at `http://127.0.0.1:8006`). Once done, launch via Walker (Super+Space → "Windows"). The launcher uses `omarchy-launch-or-focus` so a second Walker invocation focuses the existing RDP window rather than opening a duplicate.

The compose file in this repo has credentials and timezone redacted — fill in `USERNAME`, `PASSWORD`, and `TZ` before first use, or just run `omarchy-windows-vm install` and let the interactive prompts handle it. Either way, copy the result to `~/.config/windows/docker-compose.yml`.

Two post-install patches applied on top of the Omarchy fork defaults:
- `restart: "no"` — prevents the container from autostarting at boot (Docker daemon is enabled; without this Windows would start on every reboot)
- Ports bound to `127.0.0.1` — the script already does this, noted here for clarity since default Docker behavior would expose them on all interfaces

The Windows icon is copied from the Omarchy fork during `omarchy-windows-vm install` — no need to track it separately here. Storage lives in `~/.windows/` (VM disk) and `~/Windows/` (shared folder with host).

To remove everything:

```bash
omarchy-windows-vm remove
rm -rf ~/.windows ~/Windows
```

---

## Custom themes

```bash
omarchy-theme-install https://github.com/newone757/armarchy-hinterlands-theme
omarchy-theme-install https://github.com/newone757/dew-point-theme
omarchy-theme-install https://github.com/newone757/toxic-city-theme
omarchy-theme-install https://github.com/newone757/break-through-theme
omarchy-theme-install https://github.com/newone757/dead-eye-theme
omarchy-theme-install https://github.com/newone757/sullen-fog-theme
omarchy-theme-install https://github.com/newone757/frozen-bliss-theme
```
