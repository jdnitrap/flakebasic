# Tailscale client. zenbook-um3406ga adds SSH and DNS flags in zenbook-um3406ga-tailscale.nix.
# inixos publishes Nextcloud and OnlyOffice from modules/features/services/nextcloud.nix.
{
  flake.modules.nixos."tailscale" = {
    services.tailscale.enable = true;
    services.tailscale.openFirewall = true;
  };
}
