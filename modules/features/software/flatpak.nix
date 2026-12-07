# Flatpak runtime. Apps are installed by the user (no declarative list).
{
  flake.modules.nixos."flatpak" =
  { config, lib, pkgs, ... }:

  {
    services.flatpak.enable = true;

    security.polkit.extraConfig = ''
      polkit.addRule(function(action, subject) {
        if (action.id == "org.freedesktop.Flatpak.app-update" ||
            action.id == "org.freedesktop.Flatpak.runtime-update") {
          return polkit.Result.YES;
        }

        if (action.id == "org.freedesktop.packagekit.system-sources-refresh" &&
            subject.isInGroup("wheel")) {
          return polkit.Result.YES;
        }

        if (action.id.indexOf("org.freedesktop.Flatpak.") == 0) {
          if (subject.isInGroup("wheel")) {
            return polkit.Result.AUTH_ADMIN_KEEP;
          }
          return polkit.Result.NO;
        }
      });
    '';
  }
;
}
