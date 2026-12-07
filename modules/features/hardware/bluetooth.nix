# Bluetooth.
{
  flake.modules.nixos."bluetooth" =
  { config, pkgs, lib, ... }:

  {
    hardware.bluetooth.enable = true;
    hardware.bluetooth.powerOnBoot = true;
  }
;
}
