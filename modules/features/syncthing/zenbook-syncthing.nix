# zenbook Syncthing details (GUI port, folders).
# Device IDs are not in the flake — pair peers in the Syncthing GUI.
# overrideFolders/Devices stay false in shared syncthing.nix, so GUI adds remain.
{
  flake.modules.nixos."zenbook-syncthing" = {
    systemd.tmpfiles.rules = [
      "d /home/John/Documents 0755 John users -"
    ];

    services.syncthing = {
      guiAddress = "127.0.0.1:33017";

      settings = {
        folders.Documents = {
          path = "/home/John/Documents";
          # Peer names are managed in the GUI (overrideDevices/Folders = false).
          devices = [ ];
        };
      };
    };
  };
}
