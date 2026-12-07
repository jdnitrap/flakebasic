# Admin and John accounts, and passwordless sudo.
{
  flake.modules.nixos."users" =
  { config, lib, pkgs, ... }:

  {
    users.mutableUsers = true;

    users.users.Admin = {
      isNormalUser = true;
      description = "Admin";
      extraGroups = [ "wheel" "networkmanager" "video" "audio" ];
      initialPassword = "changeme";
    };

    users.users.John = {
      isNormalUser = true;
      description = "John";
      uid = 1002;
      extraGroups = [ "wheel" "networkmanager" "video" "audio" ];
      initialPassword = "j";
    };

    security.sudo.extraRules = [
      {
        users = [ "Admin" "John" ];
        commands = [
          {
            command = "ALL";
            options = [ "NOPASSWD" ];
          }
        ];
      }
    ];
  }
;
}
