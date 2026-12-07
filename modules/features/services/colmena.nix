# Colmena CLI on zenbook — push-deploy the flakebasic3 fleet over Tailscale.
# Pair with comin pull on the targets. See flakebasic3/COLMENA.md.
# Uses the colmena flake input (0.6+), not pkgs.colmena from nixpkgs (too old for colmenaHive).
{
  flake.modules.nixos."colmena" =
    { inputs, pkgs, ... }:
    {
      environment.systemPackages = [
        inputs.colmena.packages.${pkgs.system}.colmena
      ];
    };
}
