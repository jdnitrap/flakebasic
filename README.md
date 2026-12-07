# flakebasic

NixOS for several computers. The hostname after `#` picks the computer.

```bash
sudo nixos-rebuild switch --impure --flake "/home/John/Sync Obsidian/Nixos/Flakes/flakebasic#zenbook-um3406ga"
sudo nixos-rebuild switch --impure --flake "/home/John/Sync Obsidian/Nixos/Flakes/flakebasic#ilenovo"
sudo nixos-rebuild switch --impure --flake "/home/John/Sync Obsidian/Nixos/Flakes/flakebasic#inixos"
sudo nixos-rebuild switch --flake "/home/John/Sync Obsidian/Nixos/Flakes/flakebasic#katana"
```

Pins: edit `flake.nix` inputs, then `nix flake update`.

Hardware: `hosts/<hostname>/hardware-configuration.nix` when present (pure; katana). Otherwise `/etc/nixos/hardware-configuration.nix` with `--impure` (zenbook, ilenovo, inixos).

| Computer | Desktop | Home Manager setup module | Notes |
|----------|---------|---------------------------|--------|
| zenbook-um3406ga | GNOME | `home/host-zenbook-um3406ga-setup` | ASUS Zenbook; AdGuard stack; Ollama caps; asusd; assistants |
| ilenovo | GNOME | `home/host-ilenovo-setup` | Slim menu; own HM so it can diverge from zenbook |
| inixos | IceWM + LightDM | `home/host-inixos-setup` | Nextcloud, OnlyOffice |
| katana | Plasma + SDDM | `home/host-katana-setup` | MSI Katana 15; Sweet via nixpkgs (`sweet-nova`/`sweet`/`candy-icons`) + Sweet SDDM/Kvantum; NVIDIA PRIME, gaming, OpenRGB, Syncthing (John) |

Home Manager core (shell/git/editors + Grok PATH) is on every computer via `everyComputer`.
Per-host DE prefs are **not** shared `home-desktop-*` modules — each machine has `home/host-<name>-setup.nix`.

See `AGENTS.md` and `skill_setup.md`.
