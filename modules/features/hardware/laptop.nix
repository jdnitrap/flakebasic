# Shared laptop QoL: power, trim, firmware updates, memory safety, journal, tmpfs.
{
  flake.modules.nixos."laptop" =
  { config, pkgs, lib, ... }:

  {
    services.fstrim.enable = true;
    services.power-profiles-daemon.enable = true;
    services.fwupd.enable = true;

    services.smartd.enable = true;
    services.smartd.autodetect = true;

    services.journald.settings.Journal = {
      SystemMaxUse = "500M";
    };

    zramSwap.enable = true;
    services.earlyoom.enable = true;
    services.lact.enable = true;

    nix.optimise.automatic = true;

    boot.tmp.useTmpfs = true;
    boot.tmp.tmpfsSize = "50%";

    services.logind.settings.Login = {
      HandleLidSwitch = "suspend";
      HandleLidSwitchExternalPower = "lock";
      HandleLidSwitchDocked = "ignore";
    };
  }
;
}
