# hp_computer — daily-driver laptop facts (non-DE).
# Desktop is plasma + plasma-qol; HM prefs in host-hp_computer-setup.
# Admin + John come from everyComputer users; Flatpak + printing from everyComputer.
{
  flake.modules.nixos."hp_computer-host" = {
    # Machine-only NixOS options later (firmware quirks, uid overrides, etc.).
  };
}
