# Steam / Proton-GE / GameMode / Gamescope / Xbox controllers.
{
  flake.modules.nixos."gaming" =
  { config, pkgs, lib, ... }:

  {
    programs.steam = {
      enable = true;
      remotePlay.openFirewall = true;
      dedicatedServer.openFirewall = true;
      localNetworkGameTransfers.openFirewall = true;
      gamescopeSession.enable = true;
      extraCompatPackages = with pkgs; [
        proton-ge-bin
      ];
    };

    programs.gamemode.enable = true;
    programs.gamescope = {
      enable = true;
      capSysNice = true;
    };

    hardware.xone.enable = true;
    hardware.xpadneo.enable = true;

    hardware.bluetooth.settings = {
      General = {
        ClassicBondedOnly = false;
        IdleTimeout = 0;
      };
    };

    users.users.John.extraGroups = [ "gamemode" ];
    users.users.Admin.extraGroups = [ "gamemode" ];

    environment.systemPackages = with pkgs; [
      mangohud
      protonup-qt
      wineWow64Packages.stable
      winetricks
    ];
  }
  ;
}
