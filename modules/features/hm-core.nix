# Home Manager NixOS module wiring for user John.
{
  flake.modules.nixos."hm-core" =
  { inputs, pkgs, lib, ... }:

  {
    imports = [ inputs.home-manager.nixosModules.home-manager ];

    home-manager.useGlobalPkgs = true;
    home-manager.useUserPackages = true;
    home-manager.backupFileExtension = "hm-backup";

    home-manager.users.John = {
      home.stateVersion = "26.05";
      home.username = "John";
      home.homeDirectory = "/home/John";
      programs.home-manager.enable = true;
    };
  }
;
}
