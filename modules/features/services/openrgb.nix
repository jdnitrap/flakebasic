# OpenRGB + Magenta startup profile (MSI Mystic Light).
# Profile file: hosts/katana/openrgb/Magenta.orp (also usable on other hosts that list this feature).
{
  flake.modules.nixos."openrgb" =
  { config, pkgs, lib, ... }:
  let
    magentaProfile = ../../../hosts/katana/openrgb/Magenta.orp;
  in
  {
    services.hardware.openrgb = {
      enable = true;
      motherboard = "intel";
      startupProfile = "Magenta";
    };

    # Ensure Magenta.orp exists where openrgbd looks for profiles.
    system.activationScripts.openrgbMagenta.text = ''
      mkdir -p /var/lib/OpenRGB
      cp -f ${magentaProfile} /var/lib/OpenRGB/Magenta.orp
    '';

    environment.systemPackages = with pkgs; [
      (makeDesktopItem {
        name = "keyboard-lighting";
        desktopName = "Keyboard Lighting";
        genericName = "MSI Mystic Light";
        comment = "Control keyboard RGB via OpenRGB";
        exec = "openrgb";
        icon = "org.openrgb.OpenRGB";
        categories = [ "Settings" "System" "Utility" ];
        keywords = [ "RGB" "keyboard" "MSI" "Mystic" "lighting" "LED" ];
      })
      (writeShellApplication {
        name = "keyboard-lighting";
        runtimeInputs = [ openrgb ];
        text = ''
          set -euo pipefail
          DEVICE=0
          cmd=''${1:-gui}
          shift || true
          case "$cmd" in
            gui) exec openrgb "$@" ;;
            status) exec openrgb --list-devices ;;
            off) exec openrgb -d "$DEVICE" -m Off ;;
            static)
              color=''${1:?color RRGGBB required}
              exec openrgb -d "$DEVICE" -m Static -c "$color"
              ;;
            breathe|breathing)
              color=''${1:?color RRGGBB required}
              exec openrgb -d "$DEVICE" -m Breathing -c "$color"
              ;;
            cycle)
              exec openrgb -d "$DEVICE" -m "Color Cycle" -c "''${1:-FF0000}"
              ;;
            wave)
              color=''${1:?color RRGGBB required}
              exec openrgb -d "$DEVICE" -m Wave -c "$color"
              ;;
            -h|--help|help)
              cat <<'USAGE'
          keyboard-lighting — keyboard RGB (OpenRGB)

          gui | status | off
          static <RRGGBB> | breathe <RRGGBB> | wave <RRGGBB> | cycle [RRGGBB]
          USAGE
              ;;
            *)
              echo "Unknown command: $cmd (try: keyboard-lighting help)" >&2
              exit 1
              ;;
          esac
        '';
      })
    ];
  }
  ;
}
