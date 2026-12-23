# Shared laptop QoL: power, trim, firmware updates, memory safety, journal, tmpfs.
#
# power-profiles-daemon: enable stock unit only. Custom After=/Before= overrides
# (WantedBy=multi-user + Before=display-manager / multi-user) caused systemd
# ordering cycles on zenbook — boot hangs / Power Mode flaky. Let upstream +
# D-Bus activation own startup; do not gate the display manager on PPD.
{
  flake.modules.nixos."laptop" =
  { config, pkgs, lib, ... }:

  {
    services.fstrim.enable = true;
    services.power-profiles-daemon.enable = true;
    # No systemd.services.power-profiles-daemon After/Before/wantedBy overrides.

    services.fwupd.enable = true;

    services.smartd.enable = true;
    services.smartd.autodetect = true;

    services.journald.settings.Journal = {
      SystemMaxUse = "500M";
    };

    zramSwap.enable = true;
    services.earlyoom.enable = true;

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
