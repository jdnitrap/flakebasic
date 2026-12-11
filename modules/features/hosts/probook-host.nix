# HP ProBook x360 11 G1 EE — placeholder host facts.
# Fill in as this machine is brought onto the flake (desktop, sensors, etc.).
# Education BIOS often needs removable EFI (see Documents/probook-x360-configuration.nix).
{
  flake.modules.nixos."probook-host" = {
    # boot.loader.efi.canTouchEfiVariables = false;
    # boot.loader.grub.efiInstallAsRemovable = true;
  };
}
