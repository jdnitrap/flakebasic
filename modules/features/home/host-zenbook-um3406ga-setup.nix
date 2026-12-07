# HM prefs for zenbook-um3406ga (GNOME). Other GNOME hosts get their own host-*-setup.
# Shared shell/git/editors come from everyComputer.
{
  flake.modules.nixos."host-zenbook-um3406ga-setup" =
  { pkgs, lib, ... }:

  {
    home-manager.users.John = { pkgs, config, lib, ... }: {
      home.sessionVariables = {
        TERMINAL = "kitty";
      };

      xdg.enable = true;
      xdg.userDirs = {
        enable = true;
        createDirectories = true;
      };
      fonts.fontconfig.enable = true;

      dconf.settings = {
        "org/gnome/desktop/interface" = {
          color-scheme = "prefer-dark";
        };
        "org/gnome/desktop/default-applications/terminal" = {
          exec = "kitty";
          exec-arg = "";
        };
        "org/gnome/shell" = {
          always-show-log-out = true;
        };
      };

      programs.kitty = {
        enable = true;
        settings = {
          confirm_os_window_close = 0;
          shell = "${pkgs.bash}/bin/bash --login";
        };
      };
    };
  }
  ;
}
