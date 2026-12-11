# KDE Plasma themes (optional features)

Pick-one (or more) look-and-feel packs for Plasma hosts. Nothing here is on by
default — add the feature name to a machine in `modules/computers.nix`.

| Feature | What it does |
| --- | --- |
| `kde-plasma-windows-modern` | Windows 11–like Dark as machine-wide default; Light also installed |

Example (Plasma host only):

```nix
features.plasma
features.plasma-qol
features.kde-plasma-windows-modern
```

Host-specific themes that stay tied to one machine (e.g. Katana Sweet) live under
`modules/features/hosts/` instead.
