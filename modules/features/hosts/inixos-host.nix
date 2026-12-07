# Facts that belong to this iMac and not to the other computers.
{
  flake.modules.nixos."inixos-host" =
  { lib, pkgs, ... }:

  {
    # The account on this machine is already uid 1001.
    users.users.John.uid = lib.mkForce 1001;

    # IceWM has no built-in Bluetooth UI; Blueman covers that.
    services.blueman.enable = true;

    # Packaged blueman-applet unit has no WantedBy; start it with the session.
    systemd.user.services.blueman-applet = {
      description = "Blueman applet";
      wantedBy = [ "graphical-session.target" ];
      partOf = [ "graphical-session.target" ];
      after = [ "graphical-session.target" ];
      serviceConfig.ExecStart = "${pkgs.blueman}/bin/blueman-applet";
    };
  };
}
