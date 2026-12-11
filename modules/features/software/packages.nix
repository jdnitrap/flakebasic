# Programs installed on every computer, and permission for unfree packages.
{
  flake.modules.nixos."packages" =
  { config, pkgs, lib, ... }:

  {
    nixpkgs.config.allowUnfree = true;

    environment.systemPackages = with pkgs; [
      git
      gnome-software
      gh
      github-desktop
      flatpak
      wireguard-tools
      obsidian
      pciutils
      usbutils
      mesa-demos
      vulkan-tools
      libva-utils
      smartmontools
      screen
      tmux
    ];
  }
;
}
