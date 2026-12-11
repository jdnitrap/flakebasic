# HM prefs for hp_computer — keep Plasma stock (no custom theme / QoL packs).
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
        rebuild-boot = "sudo nixos-rebuild boot --impure --flake \"/home/John/Sync Obsidian/Nixos/Flakes/flakebasic#hp_computer\"";
        rebuild-switch = "sudo nixos-rebuild switch --impure --flake \"/home/John/Sync Obsidian/Nixos/Flakes/flakebasic#hp_computer\"";
      };
    };
  };
}
