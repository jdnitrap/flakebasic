# Shared laptop QoL: power, trim, firmware updates, memory safety, journal, tmpfs.
#
# power-profiles-daemon (GNOME Power Saver / Balanced / Performance):
# Upstream unit has After=multi-user.target + After=display-manager.target while
# also being pulled into the boot graph. Combined with WantedBy=multi-user and
# Before=multi-user that creates an ordering cycle; systemd deletes the start
# job, PPD stays dead, and GNOME Quick Settings omit Power Mode for that
# session (sometimes it appears later via D-Bus activation — intermittent).
#
# Fix: reset After=/Before= (empty assignment, systemd.unit(5)), depend only on
# dbus, start before the display manager, WantedBy=multi-user without
# Before=multi-user.
{
  flake.modules.nixos."laptop" =
  { config, pkgs, lib, ... }:

  {
    services.fstrim.enable = true;
    services.power-profiles-daemon.enable = true;
    systemd.services.power-profiles-daemon = {
      wantedBy = lib.mkForce [ "multi-user.target" ];
      # Prefer NixOS attrs empty so we do not re-add multi-user ordering.
      after = lib.mkForce [ ];
      before = lib.mkForce [ ];
      unitConfig = {
        After = [
          "" # reset upstream After=multi-user.target display-manager.target
          "basic.target"
          "dbus.socket"
          "dbus.service"
        ];
        Before = [
          "" # reset any Before=multi-user.target from older overrides
          "display-manager.service"
          "display-manager.target"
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
