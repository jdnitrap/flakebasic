# Podman, Distrobox, and virtual machines.
{
  flake.modules.nixos."containers" =
  { config, pkgs, ... }:

  {
    environment.systemPackages = with pkgs; [
      distrobox
      qemu
    ];

    virtualisation.podman = {
      enable = true;
      dockerCompat = false;
      defaultNetwork.settings.dns_enabled = true;
    };

    virtualisation.libvirtd.enable = true;
    virtualisation.libvirtd.qemu.package = pkgs.qemu_kvm;
    programs.virt-manager.enable = true;

    users.users.John.extraGroups = [ "libvirtd" "kvm" ];
    users.users.Admin.extraGroups = [ "libvirtd" "kvm" ];
  }
;
}
