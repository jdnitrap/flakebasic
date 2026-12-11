# HM prefs for hp_computer (John). Theme is machine-wide via
# features.hp_computer-windows-modern (/etc/xdg + systemd user service).
# Shared shell/git/editors come from everyComputer.
{
  flake.modules.nixos."host-hp_computer-setup" =
  { lib, ... }:

  {
    home-manager.users.John = { lib, ... }: {
      xdg.enable = true;
      xdg.userDirs = {
        enable = true;
        createDirectories = true;
      };

      programs.bash.shellAliases = {
        rebuild-boot = "sudo nixos-rebuild boot --flake \"/home/John/Sync Obsidian/Nixos/Flakes/flakebasic#hp_computer\"";
        rebuild-switch = "sudo nixos-rebuild switch --flake \"/home/John/Sync Obsidian/Nixos/Flakes/flakebasic#hp_computer\"";
      };
    };
  };
}
