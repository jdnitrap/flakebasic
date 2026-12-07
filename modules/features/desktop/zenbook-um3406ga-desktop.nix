# xserver installs XTerm and its launcher unless it is excluded.
{
  flake.modules.nixos."zenbook-um3406ga-desktop" = { pkgs, ... }: {
    services.xserver.excludePackages = [ pkgs.xterm ];
  };
}
