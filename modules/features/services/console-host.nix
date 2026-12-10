# Dedicated Flake Management appliance: almost no desktop/background load.
# Pair with nixos-manager-console (+ optional fleet-secrets-sidecar, openssh, tailscale).
# Hostname must be `console` (see modules/computers.nix).
{
  flake.modules.nixos."console-host" =
    { lib, pkgs, ... }:
    {
      nixpkgs.config.allowUnfree = true;

      # No GUI / session stack.
      services.xserver.enable = lib.mkForce false;
      services.displayManager.enable = lib.mkForce false;
      services.speechd.enable = lib.mkForce false;

      # Quiet the machine so RAM/CPU stay for nixos-manager eval/check/Colmena.
      documentation.enable = false;
      documentation.nixos.enable = false;
      documentation.man.enable = false;
      documentation.info.enable = false;
      documentation.doc.enable = false;

      boot.plymouth.enable = lib.mkForce false;
      services.printing.enable = lib.mkForce false;
      hardware.bluetooth.enable = lib.mkForce false;
      services.pulseaudio.enable = lib.mkForce false;
      services.pipewire.enable = lib.mkForce false;
      services.flatpak.enable = lib.mkForce false;

      # No laptop/desktop helpers.
      services.power-profiles-daemon.enable = lib.mkForce false;
      services.tlp.enable = lib.mkForce false;
      services.thermald.enable = lib.mkForce false;

      # Small journal; this box is an appliance (nixos-26.11 settings API).
      services.journald.settings.Journal = {
        SystemMaxUse = "200M";
        RuntimeMaxUse = "50M";
      };

      # Prefer work for the console over background nix-daemon noise when idle.
      nix.settings = {
        max-jobs = lib.mkDefault "auto";
        cores = lib.mkDefault 0;
        keep-outputs = lib.mkDefault false;
        keep-derivations = lib.mkDefault false;
      };

      # Lean package set for operators (console feature already adds git/colmena).
      environment.systemPackages = lib.mkForce [
        pkgs.vim
        pkgs.tmux
        pkgs.htop
        pkgs.curl
      ];

      # Headless SSH for Boxes lab (openssh feature defaults to keys-only; force passwords here).
      services.openssh = {
        enable = true;
        settings.PasswordAuthentication = lib.mkForce true; # tighten to keys-only later
        settings.KbdInteractiveAuthentication = lib.mkForce true;
      };

      networking.firewall.allowedTCPPorts = [ 22 ];

      # Optional: leave a clear MOTD.
      users.motd = ''
        Flake Management console appliance (hostname: console).
        UI: http://<this-host>:8080
        Fleet remote: jdnitrap/flakebasic3
        Secrets: /var/lib/secrets/nixos-manager-password (+ .env / .git-credentials)
      '';
    };
}
