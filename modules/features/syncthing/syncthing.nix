# Shared Syncthing for John. Host GUI/folders/devices go in
# zenbook-syncthing.nix / katana-syncthing.nix / hp_computer-syncthing.nix.
{
  flake.modules.nixos."syncthing" =
  { ... }:

  {
    systemd.tmpfiles.rules = [
      "d /home/John/Sync 0755 John users -"
    ];

    services.syncthing = {
      enable = true;
      user = "John";
      group = "users";
      dataDir = "/home/John/Sync";
      configDir = "/home/John/.config/syncthing";
      openDefaultPorts = true;
      overrideDevices = false;
      overrideFolders = false;
    };
  }
  ;
}
