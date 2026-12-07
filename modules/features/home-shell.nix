# Shared HM shell + CLI tools + Grok PATH (all machines running Grok).
{
  flake.modules.nixos."home-shell" =
  { pkgs, lib, ... }:

  {
    home-manager.users.John = { pkgs, config, lib, ... }: {
      home.packages = with pkgs; [
        ripgrep
        fd
        bat
        eza
        fzf
        jq
      ];

      home.sessionPath = [ "${config.home.homeDirectory}/.grok/bin" ];

      home.sessionVariables = {
        PAGER = "bat";
      };

      programs.bash = {
        enable = true;
        enableCompletion = true;
        shellAliases = {
          ls = "eza --group-directories-first";
          ll = "eza -l --group-directories-first";
          la = "eza -la --group-directories-first";
          cat = "bat --paging=never";
          grep = "rg";
        };
        bashrcExtra = ''
          export PATH="${config.home.homeDirectory}/.grok/bin:$PATH"
        '';
      };
    };
  }
;
}
