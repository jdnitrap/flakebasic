# Shared HM editors: micro (default), nano, neovim.
{
  flake.modules.nixos."home-editors" =
  { pkgs, lib, ... }:

  {
    home-manager.users.John = { pkgs, config, lib, ... }: {
      home.sessionVariables = {
        EDITOR = "micro";
        VISUAL = "micro";
      };

      programs.micro.enable = true;

      # HM has no programs.nano on this release; install the package instead.
      home.packages = with pkgs; [ nano ];

      programs.neovim = {
        enable = true;
        defaultEditor = false;
        viAlias = true;
        vimAlias = true;
      };
    };
  }
;
}
