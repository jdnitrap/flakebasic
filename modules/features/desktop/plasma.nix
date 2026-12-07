# Plasma 6 desktop + SDDM. List on Plasma hosts (e.g. katana).
# Per-host HM prefs live in home/host-*-setup.nix, not here.
{
  flake.modules.nixos."plasma" =
  { config, pkgs, lib, ... }:

  {
    services.xserver.enable = true;
    services.displayManager.sddm.enable = true;
    services.desktopManager.plasma6.enable = true;
    services.displayManager.defaultSession = "plasma";

    services.gvfs.enable = true;

    xdg.portal = {
      enable = true;
      extraPortals = [
        pkgs.kdePackages.xdg-desktop-portal-kde
        pkgs.xdg-desktop-portal-gtk
      ];
    };

    xdg.terminal-exec.enable = true;
  }
;
}
