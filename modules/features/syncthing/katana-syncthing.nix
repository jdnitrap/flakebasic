# katana Syncthing details (GUI port, folders, devices).
# Apply on that machine:
#   sudo nixos-rebuild switch --flake "/home/John/Sync Obsidian/Nixos/Flakes/flakebasic#katana"
{
  flake.modules.nixos."katana-syncthing" = {
    systemd.tmpfiles.rules = [
      "d /home/John/Documents 0755 John users -"
    ];

    services.syncthing = {
      guiAddress = "127.0.0.1:8384";

      settings = {
        devices.zenbook-um3406ga = {
          id = "REDACTED-ZENBOOK-DEVICE-ID";
        };

        folders.Documents = {
          path = "/home/John/Documents";
          devices = [ "zenbook-um3406ga" ];
        };
      };
    };
  };
}
