# Firmware, graphics, removable disks.
{
  flake.modules.nixos."hardware-support" =
  { config, pkgs, lib, ... }:

  {
    hardware.enableRedistributableFirmware = true;
    hardware.enableAllFirmware = true;
    hardware.firmware = with pkgs; [ sof-firmware ];

    hardware.graphics.enable = true;
    hardware.graphics.enable32Bit = true;

    services.udisks2.enable = true;
    boot.supportedFilesystems = [ "ntfs" "exfat" ];
  }
;
}
