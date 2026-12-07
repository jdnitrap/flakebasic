# Plasma QoL: KWallet PAM, KDE Connect, fonts, locate, PipeWire x11-bell off, Plasma apps.
{
  flake.modules.nixos."plasma-qol" =
  { config, pkgs, lib, ... }:

  {
    security.pam.services.sddm.kwallet.enable = true;
    security.pam.services.kde.kwallet.enable = true;

    programs.kdeconnect.enable = true;

    fonts.packages = with pkgs; [
      noto-fonts
      noto-fonts-cjk-sans
      noto-fonts-color-emoji
      nerd-fonts.jetbrains-mono
    ];

    services.locate = {
      enable = true;
      package = pkgs.plocate;
    };

    # Avoid PipeWire SEGV in libpipewire-module-x11-bell on Plasma Wayland.
    services.pipewire.extraConfig.pipewire."99-disable-x11-bell" = {
      "context.properties" = {
        "module.x11.bell" = false;
      };
    };

    environment.systemPackages = with pkgs; [
      kdePackages.yakuake
      kdePackages.partitionmanager
      kdePackages.kio-admin
      kdePackages.kcalc
      kdePackages.filelight
    ];
  }
  ;
}
