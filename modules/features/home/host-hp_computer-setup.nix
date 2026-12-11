# HM prefs for hp_computer — stock Plasma (no custom global theme).
# Optional themes live under modules/features/kde-plasma/themes/; pick in computers.nix.
# Shared shell/git/editors come from everyComputer (John).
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
