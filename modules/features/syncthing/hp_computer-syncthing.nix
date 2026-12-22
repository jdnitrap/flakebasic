# hp_computer Syncthing details (GUI port, folders).
# Device IDs are not in the flake — pair peers in the Syncthing GUI.
# After first start, share this machine's ID with zenbook/katana via the GUI (not git).
{
  flake.modules.nixos."hp_computer-syncthing" = {
    systemd.tmpfiles.rules = [
      "d /home/John/Documents 0755 John users -"
    ];

    services.syncthing = {
      guiAddress = "127.0.0.1:8384";

      settings = {
        folders.Documents = {
          path = "/home/John/Documents";
          devices = [ ];
        };
      };
    };
  };
}
