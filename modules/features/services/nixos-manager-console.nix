# nixos-manager web console on this machine (zenbook base of operations).
# Manages the separate Olympus-template fleet repo flakebasic3 — not this dendritic flake.
# Password hash file (root-only) must exist before the service starts:
#   sudo install -d -m 700 /var/lib/secrets
#   printf '%s\n' 'YOUR_PASSWORD' | nix run github:TheOlympusCloud/nixos-manager -- hash-password \
#     | sudo tee /var/lib/secrets/nixos-manager-password >/dev/null
#   sudo chmod 600 /var/lib/secrets/nixos-manager-password
{
  flake.modules.nixos."nixos-manager-console" =
    { inputs, config, pkgs, lib, ... }:
    {
      imports = [ inputs.nixos-manager.nixosModules.default ];

      services.nixos-manager = {
        enable = true;
        openFirewall = true; # :8080
        listen = "0.0.0.0:8080";
        author = {
          name = "John";
          email = "john@zenbook-um3406ga";
        };
        passwordHashFile = "/var/lib/secrets/nixos-manager-password";
        # Fleet the console owns (template layout). Dendritic flakebasic stays separate.
        remote = "https://github.com/jdnitrap/flakebasic3.git";
        # Zenbook can build; set false later if checks are too heavy.
        checks.build = true;
      };

      environment.systemPackages = [
        config.services.nixos-manager.package
        pkgs.git
      ];
    };
}
