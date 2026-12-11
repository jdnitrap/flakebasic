# HM prefs for hp_computer (Plasma daily driver). Own file so it can diverge.
# Shared shell/git/editors come from everyComputer (John). Admin is a NixOS
# account only (no HM) unless we add it later.
{
  flake.modules.nixos."host-hp_computer-setup" =
  { pkgs, lib, ... }:

  {
    programs.firefox.enable = lib.mkForce false;

    home-manager.users.John = { pkgs, config, lib, ... }: {
      home.sessionVariables = {
        EDITOR = lib.mkForce "kate";
        VISUAL = lib.mkForce "kate";
        TERMINAL = "konsole";
      };

      xdg.enable = true;
      xdg.userDirs = {
        enable = true;
        createDirectories = true;
      };
      fonts.fontconfig.enable = true;

      home.packages = with pkgs; [
        kdePackages.plasma-browser-integration
        kdePackages.kate
        kdePackages.konsole
        kdePackages.okular
        kdePackages.gwenview
        kdePackages.ark
        libreoffice-qt
        zoxide
      ];

      programs.bash = {
        shellAliases = {
          ls = lib.mkForce "eza --icons";
          ll = lib.mkForce "eza -l --icons --git";
          la = lib.mkForce "eza -la --icons --git";
          cat = lib.mkForce "bat --paging=never";
          grep = lib.mkForce "rg";
          tree = "eza --tree --icons";
          cd = "z";
          ".." = "cd ..";
          g = "git";
          gs = "git status -sb";
          gd = "git diff";
          gc = "git commit";
          gp = "git push";
          gl = "git pull";
          open = "xdg-open";
          rebuild-boot = "sudo nixos-rebuild boot --impure --flake \"/home/John/Sync Obsidian/Nixos/Flakes/flakebasic#hp_computer\"";
          rebuild-switch = "sudo nixos-rebuild switch --impure --flake \"/home/John/Sync Obsidian/Nixos/Flakes/flakebasic#hp_computer\"";
        };
        bashrcExtra = lib.mkAfter ''
          eval "$(zoxide init bash)"
          eval "$(fzf --bash)" 2>/dev/null || true
        '';
      };

      programs.firefox = {
        enable = true;
        policies = {
          DisableTelemetry = true;
          ExtensionSettings = {
            "plasma-browser-integration@kde.org" = {
              installation_mode = "force_installed";
              install_url = "https://addons.mozilla.org/firefox/downloads/latest/plasma-integration/latest.xpi";
            };
          };
        };
      };
    };
  };
}
