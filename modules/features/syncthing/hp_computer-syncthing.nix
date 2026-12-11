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
          id = "REDACTED-ZENBOOK-DEVICE-ID";
        };
        devices.katana = {
          id = "REDACTED-KATANA-DEVICE-ID";
        };

        folders.Documents = {
          path = "/home/John/Documents";
          devices = [ "zenbook" "katana" ];
        };
      };
    };
  };
}
