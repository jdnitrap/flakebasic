---
name: skill-setup
description: >
  Hardware-first NixOS (or Linux) machine bring-up playbook. Use when setting
  up a new machine, cloning a laptop/desktop, or the user asks to "set up this
  machine", "bring up hardware", or points at this skill_setup.md. Survey the
  actual hardware first; never copy another machine's PCI IDs, bus IDs, kernel
  pin, or driver choices blindly.
---

# Machine setup skill

## Goal

Bring up **this** machine cleanly: firmware, GPU, audio, power, then QoL.
Gaming and heavy apps come **after** hardware is verified.

Each machine differs. Treat every host as unknown until surveyed.

## Operating rules

1. **Survey before editing.** Run the discovery block below; write findings into comments in the config.
2. **One machine = one truth.** PCI bus IDs, CPU generation, iGPU driver (`i915` vs `xe`), NVIDIA open vs proprietary, keyboard RGB, battery charge thresholds — all come from *this* host.
3. **Hardware first, software second.** Do not add Steam/launchers until `nvidia-smi` / VA-API / audio / suspend path is sane (or N/A on this box).
4. **User owns rebuilds** unless they ask you to run them. Prefer editing `/etc/nixos` (or their flake) and telling them the rebuild command.
5. **Do not invent passwords.** Do not suspend the machine without asking.
6. **Do not limit boot generations** unless the user asks (small `/boot` is the exception — ask first).
7. Prefer **channel or flake already in use** on that machine; do not force flakes or a channel switch unless asked.

## Phase 0 — Discovery (always)

Capture and keep:

```bash
# Identity
hostnamectl
cat /sys/class/dmi/id/sys_vendor /sys/class/dmi/id/product_name /sys/class/dmi/id/product_version
cat /sys/class/dmi/id/bios_version /sys/class/dmi/id/bios_date

# CPU / kernel
lscpu | head -30
uname -r
nixos-version 2>/dev/null

# GPU / display
lspci -nn | grep -Ei 'VGA|3D|Display'
lsmod | grep -Ei 'nvidia|nouveau|amdgpu|i915|xe |radeon'
[ -e /dev/nvidia0 ] && nvidia-smi || true
ls /sys/class/drm/*/status 2>/dev/null
ls /sys/class/backlight

# Audio / net / USB extras
cat /proc/asound/cards
lspci -nn | grep -Ei 'Network|Wireless|Ethernet|Audio'
lsusb
rfkill list

# Power
ls /sys/class/power_supply
for b in /sys/class/power_supply/BAT*; do
  [ -d "$b" ] || continue
  echo "== $b =="
  for f in status capacity technology cycle_count charge_control_start_threshold charge_control_end_threshold; do
    [ -e "$b/$f" ] && echo "$f=$(cat "$b/$f")"
  done
done

# RGB / odd HID (MSI Mystic Light, etc.)
lsusb | grep -Ei 'Mystic|RGB|Steel|Corsair|Razer|1462:16'
command -v openrgb >/dev/null && openrgb --list-devices || true

# Disk / boot space
lsblk -o NAME,SIZE,FSTYPE,MOUNTPOINTS,MODEL
df -h / /boot /nix 2>/dev/null
swapon --show; free -h
```

**Decide from evidence:**

| Question | How to decide |
|---|---|
| Hybrid GPU? | Two VGA/3D devices (Intel/AMD + NVIDIA) |
| NVIDIA open modules? | Turing+ consumer often needs `hardware.nvidia.open = true` (esp. RTX 20xx+; Blackwell requires open) |
| iGPU driver | Raptor Lake and older Intel → usually `i915`. Arrow Lake / newer → check whether `xe` or `i915` is loaded; do not force `xe` on Raptor Lake |
| PRIME bus IDs | From `lspci`: `00:02.0` → `PCI:0@0:2:0` (domain-aware NixOS form). Confirm on *this* machine |
| Blacklist nouveau? | If nouveau is bound to an NVIDIA card you intend to drive with the proprietary/open stack |
| Kernel pin | If `linuxPackages_latest` fails to build NVIDIA (e.g. strncpy removed in 7.2), pin to `linuxPackages` / a known-good series for *this* nixpkgs |
| RGB | Only enable OpenRGB (or vendor tool) if a controllable device appears |
| Battery charge limits | Only if `charge_control_*` sysfs exists |
| Hostname | Prefer product-based name; ask if unclear |

## Phase 1 — Minimal NixOS skeleton

Keep `hardware-configuration.nix` from nixos-generate-config (filesystems, initrd modules, microcode hooks). Do not invent UUIDs.

In `configuration.nix` (or flake module), establish:

- Bootloader already in use (`systemd-boot` vs GRUB) — do not switch casually
- `nixpkgs.config.allowUnfree` if NVIDIA/firmware need it
- `hardware.enableRedistributableFirmware = true`
- Add `hardware.enableAllFirmware` and explicit `linux-firmware` / `sof-firmware` when Wi‑Fi/audio/GPU blobs are required (SOF laptops need `sof-firmware`)
- `services.fwupd.enable = true` (LVFS is usually on by default — verify with `fwupdmgr get-remotes`)
- Users, NetworkManager, firewall, time zone, PipeWire, desktop the user wants
- Laptop: `power-profiles-daemon` + `thermald` (Intel) or vendor equivalent; **do not** add TLP alongside power-profiles-daemon
- `services.fstrim.enable` on SSDs

Comment the **surveyed** CPU/GPU/audio in the config header.

## Phase 2 — GPU path (machine-specific)

### NVIDIA hybrid (Intel/AMD + NVIDIA)

Typical pattern (adjust bus IDs and open flag from survey):

```nix
services.xserver.videoDrivers = [ "modesetting" "nvidia" ];
hardware.nvidia = {
  modesetting.enable = true;
  powerManagement.enable = true;
  powerManagement.finegrained = true; # Turing+; disable if unstable on this box
  open = true; # required for many new cards; false for older proprietary-only
  nvidiaSettings = true;
  package = config.boot.kernelPackages.nvidiaPackages.stable;
  prime = {
    offload.enable = true;
    offload.enableOffloadCmd = true;
    intelBusId = "PCI:0@0:2:0";   # REPLACE from lspci
    nvidiaBusId = "PCI:1@0:0:0";  # REPLACE from lspci
    # amdgpuBusId = "...";       # AMD iGPU hybrids
  };
};
boot.blacklistedKernelModules = [ "nouveau" ];
services.switcherooControl.enable = true; # Plasma/GNOME "run on discrete GPU"
```

**Verify after rebuild + reboot:**

```bash
nvidia-smi
nvidia-offload glxinfo -B    # renderer must be NVIDIA
vainfo                       # Intel/AMD iGPU VA-API if applicable
```

Optional specialisation for iGPU-only battery sessions — only if hybrid.

### AMD-only / Intel-only

Skip NVIDIA modules. Enable `hardware.graphics` and the correct VA-API packages for that GPU.

### Known footgun

`boot.kernelPackages = pkgs.linuxPackages_latest` can outrun the packaged NVIDIA module (build failures). Prefer the channel default (`linuxPackages`) until the driver supports latest.

## Phase 3 — Firmware & device updates

Distinguish:

| Mechanism | Role |
|---|---|
| `linux-firmware` / `sof-firmware` / enable*Firmware | Kernel driver blobs at boot |
| `hardware.cpu.*.updateMicrocode` | CPU microcode |
| `services.fwupd` | Device firmware (BIOS, SSD, USB) via LVFS |

Do not confuse them. After fwupd is on: `fwupdmgr refresh && fwupdmgr get-updates` (user-approved apply).

## Phase 4 — Vendor extras (only if present)

- **MSI Mystic Light** (`1462:16xx`): `services.hardware.openrgb.enable = true;` + `motherboard = "intel"|"amd"`. GUI may be easy to miss — add a "Keyboard Lighting" desktop entry and/or `keyboard-lighting` CLI wrapping `openrgb`. Fn RGB keys often do nothing on Linux.
- **ASUS**: consider `asusctl` / `supergfxctl` when appropriate — survey first.
- **Framework / ThinkPad**: use their established NixOS modules if needed; do not apply MSI assumptions.

## Phase 5 — Stability QoL (safe defaults)

Add when appropriate for a daily driver:

- `zramSwap.enable = true` (especially if disk swap is small vs RAM)
- `boot.tmp.useTmpfs = true` (ask if they rely on large `/tmp` builds)
- `services.earlyoom.enable = true`
- `services.smartd.enable = true` on SSD/HDD machines
- `services.journald.extraConfig = "SystemMaxUse=500M";`
- Fonts: use **current** package names for that nixpkgs (e.g. `noto-fonts-color-emoji` may replace `noto-fonts-emoji` — if eval fails, fix the rename)
- Flatpak: `services.flatpak.enable = true` + per-user Flathub activation if requested
- Printing: CUPS + Avahi only if they print

## Phase 6 — Desktop QoL (after hardware OK)

Only if the user wants a desktop comfort pass:

- `programs.kdeconnect.enable` on Plasma/GNOME phonesync
- CLI toolkit: `ripgrep fd bat eza fzf zoxide jq tree`
- `programs.direnv` + nix-direnv; `programs.starship` (keep their login shell unless they ask to change)
- `programs.nix-ld` + `programs.appimage` (with binfmt)
- `programs.gnupg.agent`
- `wl-clipboard` / `xclip`, `mpv`, `trash-cli`, disk UI (`filelight` on KDE)

Skip Steam/GameMode/Gamescope until GPU verification is done; then use `programs.steam.extraCompatPackages` for Proton-GE (do not put `proton-ge-bin` in `environment.systemPackages` — it breaks `buildEnv`).

## Phase 7 — Verify checklist

```bash
# GPU
nvidia-smi                    # or glxinfo/vulkaninfo on AMD/Intel
nvidia-offload glxinfo -B     # hybrid only

# Media decode
vainfo | head

# Audio
wpctl status || pactl info
cat /proc/asound/cards

# RGB (if applicable)
openrgb --list-devices
# or: keyboard-lighting status

# Power
powerprofilesctl get
systemctl is-active thermald power-profiles-daemon

# Firmware services
systemctl is-enabled fwupd
fwupdmgr get-devices | head
```

Suspend/resume: ask before testing; after wake, re-check GPU (`nvidia-smi`).

## Anti-patterns

- Copying another machine's `intelBusId` / `nvidiaBusId`
- Forcing `boot.initrd.kernelModules = [ "xe" ]` because a different laptop was Arrow Lake
- Adding Steam before NVIDIA/open modules build and load
- Enabling TLP together with power-profiles-daemon
- Putting `proton-ge-bin` into `environment.systemPackages`
- Assuming battery charge thresholds exist
- Assuming Fn keyboard RGB works without OpenRGB/vendor tool
- Running `nix-channel --update` or long rebuilds if the user said they will do updates/rebuilds

## Deliverable style

When finishing a bring-up:

1. Summarize **what this machine is** (vendor, product, GPUs, audio).
2. List **what you changed** in config.
3. Give **exact verify commands** for this hardware.
4. Note **what still needs a rebuild/reboot** and what the user owns (channel update, passwords, suspend test).

## Multi-host flake (flakebasic)

Vault path: `/home/John/Sync Obsidian/Nixos/Flakes/flakebasic`.

- Menu: `modules/computers.nix`. Hostname attribute = `networking.hostName`.
- This Zenbook: **`zenbook-um3406ga`** (formerly nixasus). Others: **ilenovo** (GNOME), **inixos** (IceWM). Plasma feature exists for a future KDE host.
- Keep the flakebasic feature-file layout. Port machine config into `modules/features/`; do not replace the menu with a flat `/etc/nixos` tree.
- Pins: **`flake.lock`** (`nix flake update`). Do not use tack.
- Rebuild: `sudo nixos-rebuild switch --flake "<vault>/flakebasic#<hostname>" --impure`.
- Disks: `/etc/nixos/hardware-configuration.nix` only (`--impure`).

## Home Manager across desktops

- Shared on everyComputer: `hm-core`, `home-shell`, `home-git`, `home-editors`.
- DE-specific (list per host): `home-desktop-gnome`, `home-desktop-cinnamon`, `home-desktop-plasma`.
- GNOME **package** stripping stays in NixOS `features/desktop/gnome.nix`. HM only holds user prefs.
- **Grok on every machine:** `home-shell` puts `~/.grok/bin` on PATH via `sessionPath` **and** `bashrcExtra` (Kitty is often non-login).
- Kitty non-login shells do not load `hm-session-vars` alone — keep the bashrc PATH export.

## AMD Zenbook notes (UM3406GA)

- Single GPU: Radeon 840M (`amdgpu`). No NVIDIA/PRIME.
- NPU node is `/dev/accel/accel0` (not `/dev/accel0`).
- ASUS Bluetooth soft-block: unblock via host feature / rfkill oneshot.
- Battery: end threshold via asusd (e.g. 80%). Sysfs may lack start threshold.
- Ollama: Vulkan iGPU, `127.0.0.1`, `MAX_LOADED_MODELS=1`, `NUM_PARALLEL=1`.
- Do not add TLP with power-profiles-daemon. Skip thermald on AMD.

## Copying this skill to other machines

```bash
# On a machine that already has this file:
scp ~/skill_setup.md user@other-host:~/
# Point Grok at it: "follow ~/skill_setup.md to set up this machine"
```

Optional: install as a Grok skill on a machine by copying into that host's skills directory as `SKILL.md` with the same YAML frontmatter — keep **one** living copy per machine tree; do not fork divergent playbooks without need.
