# Grok and Claude. zenbook-um3406ga lists this. The packages are unfree.
{
  flake.modules.nixos."assistants" = { pkgs, ... }: {
    environment.systemPackages = [
      pkgs.grok-build
      pkgs.claude-code
    ];
  };
}
