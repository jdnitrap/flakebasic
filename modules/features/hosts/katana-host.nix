# MSI Katana 15 machine facts and extras not covered by shared features.
{
  flake.modules.nixos."katana-host" =
  { config, pkgs, lib, ... }:

  {
    # Installed from 25.11; keep stateVersion on this disk.
    system.stateVersion = lib.mkForce "25.11";

    # Match previous lid behavior on this laptop (shared laptop.nix uses lock on AC).
    services.logind.settings.Login = {
      HandleLidSwitchExternalPower = lib.mkForce "ignore";
    };

    services.thermald.enable = true;

    # Match previous /etc/nixos auto-upgrade / GC habits (no reboot).
    system.autoUpgrade = {
      enable = true;
      allowReboot = false;
      dates = "02:00";
      randomizedDelaySec = "45min";
    };
    nix.gc = {
      automatic = true;
      dates = "weekly";
      options = "--delete-older-than 14d";
    };
    documentation.nixos.enable = false;

    # Podman docker CLI compat (shared containers.nix leaves this false).
    virtualisation.podman.dockerCompat = lib.mkForce true;
    virtualisation.containers.enable = true;
    virtualisation.spiceUSBRedirection.enable = true;
    virtualisation.libvirtd.qemu.swtpm.enable = true;

    users.users.John.extraGroups = [ "input" "bluetooth" "podman" ];
    users.users.Admin.extraGroups = [ "input" "bluetooth" "podman" ];

    programs.starship.enable = true;
    programs.direnv = {
      enable = true;
      nix-direnv.enable = true;
    };
    programs.nix-ld.enable = true;
    programs.appimage = {
      enable = true;
      binfmt = true;
    };
    programs.gnupg.agent = {
      enable = true;
      enableSSHSupport = true;
    };

    system.userActivationScripts.flatpakFlathub.text = ''
      ${pkgs.flatpak}/bin/flatpak remote-add --user --if-not-exists flathub \
        https://dl.flathub.org/repo/flathub.flatpakrepo || true
    '';

    environment.systemPackages = with pkgs; [
      # Hardware inspection (beyond shared packages.nix)
      lshw
      lm_sensors
      powertop
      brightnessctl
      guvcview
      wl-clipboard
      xclip
      ripgrep
      fd
      bat
      eza
      fzf
      zoxide
      jq
      tree
      mpv
      trash-cli
      podman-compose
      restic
      borgbackup
      spice-gtk
      virt-viewer
      wget
      curl
      htop
      btop
      tmux
    ];
  }
  ;
}
