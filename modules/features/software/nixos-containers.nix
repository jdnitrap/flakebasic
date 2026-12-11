# NixOS declarative containers (systemd-nspawn via `containers.<name>`).
# Separate from software/containers.nix (Podman / Distrobox / libvirt).
# Declare actual containers on a host feature or here later; this only enables the stack.
{
  flake.modules.nixos."nixos-containers" =
  { pkgs, ... }:

  {
    boot.enableContainers = true;

    environment.systemPackages = [
      pkgs.nixos-container
    ];
  }
  ;
}
