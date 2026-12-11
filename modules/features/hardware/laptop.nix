# Shared laptop QoL: power, trim, firmware updates, memory safety, journal, tmpfs.
#
# Upstream PPD/LACT units use After=multi-user.target (PPD also After=display-manager)
# while WantedBy=multi-user. That deadlocks boot: multi-user waits for them, they wait
# for multi-user, GDM never starts, plymouth-quit-wait hangs.
# unitConfig After = [ "" ... ] emits an empty After= first, which resets the vendor
# list (systemd.unit(5)).
{
  flake.modules.nixos."laptop" =
  { config, pkgs, lib, ... }:

  {
    services.fstrim.enable = true;
    services.power-profiles-daemon.enable = true;
    systemd.services.power-profiles-daemon = {
      wantedBy = lib.mkForce [ "multi-user.target" ];
      unitConfig = {
        After = [
          ""
          "basic.target"
          "dbus.socket"
        ];
        Before = [
          "multi-user.target"
          "display-manager.service"
          "graphical.target"
        ];
      };
    };
    services.fwupd.enable = true;

    services.smartd.enable = true;
    services.smartd.autodetect = true;

    services.journald.settings.Journal = {
      SystemMaxUse = "500M";
    };

    zramSwap.enable = true;
    services.earlyoom.enable = true;
    services.lact.enable = true;
    systemd.services.lactd = lib.mkIf config.services.lact.enable {
      unitConfig = {
        After = [
          ""
          "basic.target"
        ];
      };
    };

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
