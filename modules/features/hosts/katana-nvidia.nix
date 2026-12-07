# MSI Katana hybrid Intel i915 + NVIDIA RTX (open modules) PRIME offload.
{
  flake.modules.nixos."katana-nvidia" =
  { config, pkgs, lib, ... }:

  {
    # Default kernel: linuxPackages_latest has broken NVIDIA open on this nixpkgs pin.
    boot.kernelPackages = pkgs.linuxPackages;
    boot.kernelParams = [ "nvidia_drm.fbdev=1" ];
    boot.blacklistedKernelModules = [ "nouveau" ];

    hardware.firmware = with pkgs; [ linux-firmware ];

    hardware.graphics = {
      enable = true;
      enable32Bit = true;
      extraPackages = with pkgs; [
        intel-media-driver
        vpl-gpu-rt
        intel-compute-runtime
      ];
      extraPackages32 = with pkgs.pkgsi686Linux; [
        intel-media-driver
      ];
    };

    environment.sessionVariables = {
      LIBVA_DRIVER_NAME = "iHD";
    };

    services.xserver.videoDrivers = [ "modesetting" "nvidia" ];

    hardware.nvidia = {
      modesetting.enable = true;
      powerManagement.enable = true;
      powerManagement.finegrained = true;
      open = true;
      nvidiaSettings = true;
      package = config.boot.kernelPackages.nvidiaPackages.stable;

      prime = {
        offload.enable = true;
        offload.enableOffloadCmd = true;
        intelBusId = "PCI:0@0:2:0";
        nvidiaBusId = "PCI:1@0:0:0";
      };
    };

    services.switcherooControl.enable = true;
    hardware.nvidia-container-toolkit.enable = true;

    specialisation = {
      battery-saver.configuration = {
        system.nixos.tags = [ "battery-saver" ];
        hardware.nvidia = {
          prime.offload.enable = lib.mkForce false;
          prime.offload.enableOffloadCmd = lib.mkForce false;
          powerManagement.enable = lib.mkForce false;
          powerManagement.finegrained = lib.mkForce false;
        };
      };
    };

    environment.systemPackages = with pkgs; [
      nvtopPackages.full
      intel-gpu-tools
    ];
  }
  ;
}
