# Flake Management console on this machine (zenbook base of operations).
# Manages the fleet repo flakebasic3 — not this dendritic flakebasic tree.
# Password hash file (root-only) must exist before the service starts:
#   sudo install -d -m 700 /var/lib/secrets
#   printf '%s\n' 'YOUR_PASSWORD' | nix run github:jdnitrap/flake-management -- hash-password \
#     | sudo tee /var/lib/secrets/nixos-manager-password >/dev/null
#   sudo chmod 600 /var/lib/secrets/nixos-manager-password
#
# GitHub HTTPS push uses *your* gh credentials, copied into the console home
# (ProtectSystem=strict cannot read /var/lib/secrets for the helper file):
#   /var/lib/nixos-manager/.git-credentials   # https://USER:TOKEN@github.com (mode 600)
#   /var/lib/secrets/nixos-manager.env        # GIT_CONFIG_* → credential.helper=store
# Refresh: gh auth token | sudo -u nixos-manager tee /var/lib/nixos-manager/.git-credentials
# Keep remote as plain https://github.com/… (no token in the URL). Never commit these files.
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
        # Fleet the console owns (flakebasic3). Dendritic flakebasic stays separate.
        remote = "https://github.com/jdnitrap/flakebasic3.git";
        # GitHub HTTPS credentials for push (see header comment).
        environmentFile = "/var/lib/secrets/nixos-manager.env";
        # Auto-detect olympus vs dendritic from the working copy (computers.nix / manager/).
        layout = "auto";
        # Zenbook can build; set false later if checks are too heavy.
        checks.build = true;
        # Public DNS inside the service only (host may keep dns-lock).
        checks.dns = [
          "9.9.9.9"
          "1.1.1.1"
        ];
        # Design B admin API beside the fleet-secrets-sidecar store.
        meshSecretsDir = "/var/lib/fleet-secrets";
      };

      environment.systemPackages = [
        config.services.nixos-manager.package
        pkgs.git
        pkgs.colmena
      ];
    };
}
