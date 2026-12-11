# Flatpak runtime. Apps are installed by the user (no declarative list).
# Flathub is added per-user (--user) so each account has its own remotes/apps.
{
  flake.modules.nixos."flatpak" =
  { config, lib, pkgs, ... }:

  {
    services.flatpak.enable = true;

    # Per-user Flathub (not --system). Runs once per login session user.
    systemd.user.services.flathub-remote = {
      description = "Add Flathub Flatpak remote for this user";
      wantedBy = [ "default.target" ];
      after = [ "network-online.target" ];
      wants = [ "network-online.target" ];
      serviceConfig = {
        Type = "oneshot";
        RemainAfterExit = true;
        ExecStart = "${pkgs.flatpak}/bin/flatpak remote-add --user --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo";
      };
    };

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
