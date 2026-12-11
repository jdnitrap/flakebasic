# This is the menu. Each computer is a list of feature names.
# A feature file under modules/features does nothing until a computer lists it.
# Disk layout: prefer hosts/<name>/hardware-configuration.nix in the flake;
# fall back to /etc/nixos/hardware-configuration.nix when that file is missing (--impure).
{ config, inputs, lib, ... }:
let
  features = config.flake.modules.nixos;

  impureHardware = /etc/nixos/hardware-configuration.nix;
  impureCheck = builtins.tryEval (builtins.pathExists impureHardware);
  impureFound = impureCheck.success && impureCheck.value;

  # Flake-local hardware per host (pure). Path is relative to this file (modules/).
  hostHardware = hostName: ../hosts/${hostName}/hardware-configuration.nix;
  hostHardwareModules = hostName:
    let
      p = hostHardware hostName;
      check = builtins.tryEval (builtins.pathExists p);
    in
    if check.success && check.value then [ p ]
    else lib.optional impureFound impureHardware;

  everyComputer = [
    features.fallback-root
    features.hardware-support
    features.printing
    features.locale
    features.sound
    features.state-version
    features.packages
    features.boot
    features.networking
    features.users
    features.flatpak
    features.flakes
    features.laptop
    features.hm-core
    features.home-shell
    features.home-git
    features.home-editors
    features.nixos-containers
  ];

  computer = hostName: extras:
    inputs.nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      specialArgs = { inherit inputs; };
      modules =
        everyComputer
        ++ extras
        ++ [ { networking.hostName = hostName; } ]
        ++ hostHardwareModules hostName;
    };

  # Lean appliance hosts: no desktop / HM / flatpak / sound / printing / laptop stack.
  # Most CPU/RAM stay available for Flake Management (eval, checks, Colmena).
  everyConsole = [
    features.fallback-root
    # No hardware-support (desktop firmware/unfree); console-host stays lean for VMs.
    features.locale
    features.state-version
    features.boot
    features.networking
    features.users
    features.flakes
    features.nixos-containers
  ];

  consoleComputer = hostName: extras:
    inputs.nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      specialArgs = { inherit inputs; };
      modules =
        everyConsole
        ++ extras
        ++ [ { networking.hostName = hostName; } ]
        ++ hostHardwareModules hostName;
    };
in
{
  flake.nixosConfigurations = {
    # Dedicated Flake Management appliance (Boxes VM / future bare metal).
    # Install: hostname `console`, then:
    #   sudo nixos-rebuild switch --flake .#console --impure
    # (Replace hosts/console/hardware-configuration.nix after first real disk layout.)
    console = consoleComputer "console" [
      features."console-host"
      features.openssh
      features.tailscale
      features."nixos-manager-console"
      features."fleet-secrets-sidecar"
      features.colmena
    ];

    zenbook = computer "zenbook" [
      features.gnome
      features.zenbook-desktop
      features.zenbook-host
      features.host-zenbook-setup
      features.autologin
      features.bluetooth
      features.openssh
      features.loose-reverse-path
      features.tailscale
      features.zenbook-tailscale
      features.assistants
      # AdGuard + dns-lock off on zenbook for now.
      # features.adguard
      # features.dns-lock
      features.opensnitch
      features.apparmor
      # No Hermes / Ollama / local-ai on zenbook — keeps boot free of model oneshots.
      # features.hermes
      # features.local-ai
      features.containers
      features.syncthing
      features.zenbook-syncthing
    ];

    ilenovo = computer "ilenovo" [
      features.gnome
      features.host-ilenovo-setup
    ];

    inixos = computer "inixos" [
      features.icewm
      features.lightdm
      features.host-inixos-setup
      features.autologin
      features.bluetooth
      features.loose-reverse-path
      features.tailscale
      features.nextcloud
      features.onlyoffice
      features.inixos-host
    ];

    # MSI Katana 15 — Plasma, Sweet, NVIDIA PRIME, gaming, OpenRGB.
    katana = computer "katana" [
      features.plasma
      features.plasma-qol
      features.host-katana-setup
      features.katana-host
      features.katana-sweet
      features.katana-nvidia
      features.gaming
      features.openrgb
      features.syncthing
      features.katana-syncthing
      features.bluetooth
      features.tailscale
      features.containers
    ];

    # HP ProBook x360 11 G1 EE — placeholder (add desktop / features later).
    probook = computer "probook" [
      features.probook-host
      features.host-probook-setup
    ];

    # hp_computer — Plasma 6 + SDDM + plasma-qol (stock theme).
    # Optional Plasma themes: modules/features/kde-plasma/themes/ (not enabled here).
    # Admin + John, Flatpak, printing, git/gh via everyComputer packages.
    hp_computer = computer "hp_computer" [
      features.plasma
      features.plasma-qol
      features.hp_computer-host
      features.host-hp_computer-setup
      features.bluetooth
      features.openssh
      features.tailscale
      features.assistants
      features.syncthing
      features.hp_computer-syncthing
    ];
  };
}
