# hp_computer Syncthing details (GUI port, folders, devices).
# After first start, put this machine's device ID into zenbook/katana syncthing modules.
{
  flake.modules.nixos."hp_computer-syncthing" = {
    systemd.tmpfiles.rules = [
      "d /home/John/Documents 0755 John users -"
    ];

    services.syncthing = {
      guiAddress = "127.0.0.1:8384";

      settings = {
        devices.zenbook = {
          id = "6AGTOFV-MTCPT5G-4CG67CB-66LKOXL-6CLSPR3-FI7OJPB-GJOZYBG-OIKTJQ2";
        };
        devices.katana = {
          id = "ILWFFS3-Z4M4XDI-YWXA72U-SU3QTGP-DQKL4WS-UZ6ZGJU-UKVMIIX-KTFK4AI";
        };

        folders.Documents = {
          path = "/home/John/Documents";
          devices = [ "zenbook" "katana" ];
        };
      };
    };
  };
}
