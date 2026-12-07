# Colmena CLI on zenbook — push-deploy the flakebasic3 fleet over Tailscale.
# Pair with comin pull on the targets. See flakebasic3/COLMENA.md.
# Install pkgs.colmena from nixpkgs (binary cache). flakebasic3 still pins the
# colmena flake input for colmena.lib.makeHive (hive API).
{
  flake.modules.nixos."colmena" = { pkgs, ... }: {
    environment.systemPackages = [ pkgs.colmena ];
  };
}
