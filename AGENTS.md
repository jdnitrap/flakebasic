# Agents

`modules/computers.nix` is the menu. `everyComputer` is included on every host.
Each computer then adds only the feature names in its own list. The hostname is
the name passed to `computer`.

## Layout

- `flake.nix` — classic flake inputs; pins live in `flake.lock` (`nix flake update`).
- This tree is a **path flake** (no `.git`). Nix uses the directory as-is; there is no “Git tree is dirty” warning. No GitHub/`gh` required for flakebasic.
- `modules/features/` — one topic per file; inert until listed.
- `modules/features/home/host-<name>-setup.nix` — **per-host Home Manager** (DE and machine prefs for John). Do not share one `home-desktop-*` across machines that may diverge.
- Shared HM on everyComputer: `home-shell` / `home-git` / `home-editors` (+ `hm-core`).
- `modules/features/hosts/` — machine-only NixOS facts (`zenbook-host`, `katana-host`, `katana-sweet`, `katana-nvidia`, …).
- `modules/features/kde-plasma/themes/` — **optional** Plasma look-and-feel packs (inert until listed). Example: `features.kde-plasma-windows-modern`. See that folder’s README.
- Hardware: prefer `hosts/<hostname>/hardware-configuration.nix` in the flake (pure). If missing, fall back to `/etc/nixos/hardware-configuration.nix` (needs `--impure`). Do not commit secrets.
- Katana Sweet: nixpkgs `sweet-nova` + `sweet` + `candy-icons` + `sweet-folders`; GitHub `Sweet-kde` + **`Sweet-sddm-v2`**; local `hosts/katana/wallpapers/` (Plymouth + Sweet-Wallpapers); OpenRGB `hosts/katana/openrgb/Magenta.orp`. Cutover notes: `hosts/katana/CUTOVER.md`.

## Rules

- Prefer editing a feature file over growing `computers.nix`.
- A computer-specific change goes in that host's feature (e.g. `tailscale/zenbook-tailscale.nix` or `home/host-katana-setup.nix`).
- New Plasma/GNOME/Cinnamon/IceWM box → new `home/host-<hostname>-setup.nix`, not reuse of another host's setup module.
- Grok CLI: every host that runs Grok should list `home-shell` (already in everyComputer) so `~/.grok/bin` is on PATH.
- Bring-up playbook: `skill_setup.md` in this repo and under `Nixos/Flakes/`.

## Rebuild

```bash
sudo nixos-rebuild switch --impure --flake "/home/John/Sync Obsidian/Nixos/Flakes/flakebasic#zenbook"
sudo nixos-rebuild switch --impure --flake "/home/John/Sync Obsidian/Nixos/Flakes/flakebasic#inixos"
sudo nixos-rebuild switch --flake "/home/John/Sync Obsidian/Nixos/Flakes/flakebasic#katana"
sudo nixos-rebuild switch --impure --flake "/home/John/Sync Obsidian/Nixos/Flakes/flakebasic#probook"
sudo nixos-rebuild switch --impure --flake "/home/John/Sync Obsidian/Nixos/Flakes/flakebasic#hp_computer"
```

Add `--impure` when a host still relies on `/etc/nixos/hardware-configuration.nix` (no `hosts/<name>/hardware-configuration.nix`).
