# flakebasic

NixOS for several computers. The hostname after `#` picks the computer.

```bash
sudo nixos-rebuild switch --impure --flake "/home/John/Sync Obsidian/Nixos/Flakes/flakebasic#zenbook"
sudo nixos-rebuild switch --impure --flake "/home/John/Sync Obsidian/Nixos/Flakes/flakebasic#ilenovo"
sudo nixos-rebuild switch --impure --flake "/home/John/Sync Obsidian/Nixos/Flakes/flakebasic#inixos"
sudo nixos-rebuild switch --flake "/home/John/Sync Obsidian/Nixos/Flakes/flakebasic#katana"
```

Pins: edit `flake.nix` inputs, then `nix flake update`.

Hardware: `hosts/<hostname>/hardware-configuration.nix` when present (pure; katana). Otherwise `/etc/nixos/hardware-configuration.nix` with `--impure` (zenbook, ilenovo, inixos).

| Computer | Desktop | Home Manager setup module | Notes |
|----------|---------|---------------------------|--------|
| zenbook | GNOME | `home/host-zenbook-setup` | ASUS Zenbook; AdGuard stack; GNOME power profiles; assistants |
| ilenovo | GNOME | `home/host-ilenovo-setup` | Slim menu; own HM so it can diverge from zenbook |
| inixos | IceWM + LightDM | `home/host-inixos-setup` | Nextcloud, OnlyOffice |
| katana | Plasma + SDDM | `home/host-katana-setup` | MSI Katana 15; Sweet via nixpkgs (`sweet-nova`/`sweet`/`candy-icons`) + Sweet SDDM/Kvantum; NVIDIA PRIME, gaming, OpenRGB, Syncthing (John) |
| probook | (placeholder) | `home/host-probook-setup` | HP ProBook x360 11 G1 EE; fill features later |
| hp_computer | Plasma + SDDM + plasma-qol | `home/host-hp_computer-setup` | Plasma 6 stock theme; Admin + John; Flatpak/printing/git/gh; Grok + Claude; Syncthing Documents; BT, SSH, Tailscale. Optional Plasma themes: `modules/features/kde-plasma/themes/` (e.g. `kde-plasma-windows-modern`) |

Home Manager core (shell/git/editors + Grok PATH) is on every computer via `everyComputer`.
Per-host DE prefs are **not** shared `home-desktop-*` modules — each machine has `home/host-<name>-setup.nix`.

See `AGENTS.md` and `skill_setup.md`.
