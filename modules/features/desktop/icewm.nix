# IceWM session. Pair with lightdm (or another display manager) on the host.
{
  flake.modules.nixos."icewm" =
  { pkgs, ... }:

  {
    services.xserver.enable = true;
    services.xserver.excludePackages = [ pkgs.xterm ];
    services.xserver.windowManager.icewm.enable = true;
    services.displayManager.defaultSession = "none+icewm";

    services.gvfs.enable = true;

    # GTK apps / nm-applet expect dconf (full DEs enable this themselves).
    programs.dconf.enable = true;

    # IceWM has no built-in network UI; classic XEmbed tray (not AppIndicator).
    programs.nm-applet.enable = true;
    programs.nm-applet.indicator = false;

    xdg.portal = {
      enable = true;
      extraPortals = [ pkgs.xdg-desktop-portal-gtk ];
      config.icewm = {
        default = [ "gtk" ];
      };
    };

    xdg.terminal-exec.enable = true;
  }
  ;
}
