# Shared laptop QoL: power, trim, firmware updates, memory safety, journal, tmpfs.
# PPD unit ships After=display-manager; that races GNOME/Plasma session start.
# Start before the DM so Quick Settings / PowerDevil see profiles at login.
{
  flake.modules.nixos."laptop" =
  { config, pkgs, lib, ... }:

  {
    services.fstrim.enable = true;
    services.power-profiles-daemon.enable = true;
    systemd.services.power-profiles-daemon = {
      wantedBy = lib.mkForce [ "multi-user.target" ];
      after = lib.mkForce [ ];
      before = [ "display-manager.service" "graphical.target" ];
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
