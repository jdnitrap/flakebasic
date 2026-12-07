# zenbook-um3406ga Syncthing details (GUI port, folders, devices).
# overrideFolders/Devices stay false in shared syncthing.nix, so GUI adds remain.
{
  flake.modules.nixos."zenbook-um3406ga-syncthing" = {
    systemd.tmpfiles.rules = [
      "d /home/John/Documents 0755 John users -"
    ];

    services.syncthing = {
      guiAddress = "127.0.0.1:33017";

      settings = {
        devices.katana = {
          id = "ILWFFS3-Z4M4XDI-YWXA72U-SU3QTGP-DQKL4WS-UZ6ZGJU-UKVMIIX-KTFK4AI";
        };

        folders.Documents = {
          path = "/home/John/Documents";
          devices = [ "katana" ];
        };
      };
    };
  };
}
