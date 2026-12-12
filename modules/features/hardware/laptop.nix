# Shared laptop QoL: power, trim, firmware updates, memory safety, journal, tmpfs.
#
# Upstream PPD has After=multi-user + After=display-manager while also being pulled
# into the boot graph; that races GNOME and can cycle. Reset After= (empty first
# line, systemd.unit(5)), start before the display manager, and do not use
# Before=multi-user with WantedBy=multi-user (that cycle leaves PPD inactive and
# hides GNOME Power Saver / Balanced / Performance).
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
