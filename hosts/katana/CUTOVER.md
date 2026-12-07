# Katana cutover (`/etc/nixos` → `flakebasic#katana`)

You run update/rebuild yourself. This file is the checklist.

## Rebuild (prefer `boot` first)

```bash
cd "/home/admin/Sync Obsidian/Nixos/Flakes/flakebasic"   # or /home/John/... after migrate
# optional: nix flake update
sudo nixos-rebuild boot --flake ".#katana"
sudo reboot
```

If Nix complains that files are untracked under `/home/admin`’s git repo, rebuild from a path copy or use:

```bash
sudo nixos-rebuild boot --impure --expr 'let f = builtins.getFlake (toString /home/admin/Sync\ Obsidian/Nixos/Flakes/flakebasic); in f.nixosConfigurations.katana'
```

(Or add/commit the flake tree in that git repo.)

## Accounts

- Flake users: **Admin** + **John** (NOPASSWD sudo). Daily driver: **John** (`uid` 1002).
- Live machine today: `admin` / `user1`. After cutover, log in as **John**.
- Migrate home: copy/rsync `/home/admin` → `/home/John` (or move carefully), then fix ownership.
- Syncthing (John): shared `modules/features/syncthing/syncthing.nix` plus host
  `katana-syncthing.nix` (GUI `http://127.0.0.1:8384`, folder **Documents** →
  `/home/John/Documents`, device **zenbook-um3406ga**).
- Keep Syncthing’s device ID stable: copy the existing
  `/home/John/.config/syncthing` (or old admin config) into place before the
  first start. A fresh config gets a new ID and zenbook will not recognize this
  machine until you update both host syncthing modules with the new IDs.
- Also ensure `/home/John/Documents` exists (tmpfiles creates it when the
  katana syncthing feature is active).

## After first boot as John

- `gh auth login`
- `sudo tailscale up` (if used)
- Confirm Syncthing: GUI on `8384`, Documents shared with zenbook
- Confirm Sweet SDDM (`Sweet-sddm-v2`), Plymouth, NVIDIA offload (`nvidia-offload`, `nvidia-smi`), OpenRGB Magenta
- System Settings → Wallpaper: Sweet-space / Sweet-S1… should appear

## After cutover is stable

Replace `/etc/nixos/configuration.nix` with a short pointer so nobody edits the old monolith:

```nix
# Managed by flakebasic — do not edit for day-to-day changes.
#   sudo nixos-rebuild boot --flake "/home/John/Sync Obsidian/Nixos/Flakes/flakebasic#katana"
{ }
```

Keep `hardware-configuration.nix` only as a backup; the flake already has `hosts/katana/hardware-configuration.nix`.
