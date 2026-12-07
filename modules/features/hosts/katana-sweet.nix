# Full Sweet stack for katana from nixpkgs + GitHub + local wallpapers.
# - sweet-nova: Plasma LNF, Kvantum, Aurorae, colors, Konsole, cursors
# - Sweet-sddm-v2: newer Plasma 6 SDDM (GitHub)
# - sweet / candy-icons / sweet-folders: GTK + icons
# - Sweet-kde: Plasma desktop theme
# - Local Sweet-Wallpapers + Sweet Plymouth (hosts/katana/wallpapers)
# Overrides shared boot.nix circuit theme and generation limit.
{
  flake.modules.nixos."katana-sweet" =
  { config, pkgs, lib, ... }:
  let
    wallpapers = ../../../hosts/katana/wallpapers;
    sweetWallpaper = wallpapers + "/Sweet-space.png";
    sweetLogo = wallpapers + "/sweetlogo.png";
    sweetWallpapersSrc = wallpapers + "/Sweet-Wallpapers";

    sweet-kde-desktop = pkgs.stdenvNoCC.mkDerivation {
      pname = "sweet-kde-desktoptheme";
      version = "unstable-2024-09-11";
      src = pkgs.fetchFromGitHub {
        owner = "EliverLara";
        repo = "Sweet-kde";
        rev = "9f311e1497c749c5463007dcaf15c06376b4db5f";
        hash = "sha256-rGDXRZiIddn2t8mVQNdwpe/loe+9IIe++E7BGu42AKA=";
      };
      installPhase = ''
        runHook preInstall
        mkdir -p $out/share/plasma/desktoptheme/Sweet
        cp -a . $out/share/plasma/desktoptheme/Sweet/
        runHook postInstall
      '';
      meta = {
        description = "Sweet Plasma desktop theme (EliverLara/Sweet-kde)";
        homepage = "https://github.com/EliverLara/Sweet-kde";
        license = lib.licenses.cc-by-sa-40;
      };
    };

    # Newer Plasma 6 SDDM theme (replaces sweet-nova's older Sweet SDDM).
    sweet-sddm-v2 = pkgs.stdenvNoCC.mkDerivation {
      pname = "sweet-sddm-v2";
      version = "unstable-2025-01-15";
      src = pkgs.fetchFromGitHub {
        owner = "EliverLara";
        repo = "Sweet-sddm-v2";
        rev = "5958b866d3801c7332e84888bd1e0e1d0358f581";
        hash = "sha256-cUBu9A9nenK0X3MuGAuhN9nHG44YvepAx6j4wbOAe6E=";
      };
      dontBuild = true;
      installPhase = ''
        runHook preInstall
        mkdir -p $out/share/sddm/themes/Sweet-sddm-v2
        cp -a . $out/share/sddm/themes/Sweet-sddm-v2/
        runHook postInstall
      '';
      meta = {
        description = "Sweet SDDM theme for Plasma 6";
        homepage = "https://github.com/EliverLara/Sweet-sddm-v2";
        license = lib.licenses.gpl3Plus;
      };
    };

    # Local Sweet wallpaper set → Plasma wallpaper chooser.
    sweet-wallpapers = pkgs.runCommand "sweet-wallpapers" { } ''
      mkdir -p $out/share/wallpapers
      for img in Sweet-space Sweet-S1 Sweet-S2 Sweet-S3 Sweet-S4 Sweet-S5; do
        src="${sweetWallpapersSrc}/$img.png"
        if [ ! -f "$src" ]; then
          echo "missing $src" >&2
          exit 1
        fi
        mkdir -p "$out/share/wallpapers/$img/contents/images"
        cp "$src" "$out/share/wallpapers/$img/contents/images/1920x1080.png"
        cat > "$out/share/wallpapers/$img/metadata.json" <<EOF
{
  "KPlugin": {
    "Authors": [ { "Name": "EliverLara" } ],
    "Id": "$img",
    "License": "CC-BY-SA-4.0",
    "Name": "$img",
    "Name[en_US]": "$img"
  }
}
EOF
      done
      # Also keep the flat pack path for Image wallpaper browsing
      mkdir -p $out/share/wallpapers/Sweet-Wallpapers
      cp -a ${sweetWallpapersSrc}/. $out/share/wallpapers/Sweet-Wallpapers/
    '';

    sweet-plymouth = pkgs.runCommand "sweet-plymouth" { } ''
      mkdir -p $out/share/plymouth/themes/sweet
      cp ${sweetWallpaper} $out/share/plymouth/themes/sweet/background.png
      cp ${sweetLogo} $out/share/plymouth/themes/sweet/logo.png
      cat > $out/share/plymouth/themes/sweet/sweet.plymouth <<EOF
[Plymouth Theme]
Name=sweet
Description=Sweet KDE wallpaper splash
ModuleName=script

[script]
ImageDir=$out/share/plymouth/themes/sweet
ScriptFile=$out/share/plymouth/themes/sweet/sweet.script
EOF
      cat > $out/share/plymouth/themes/sweet/sweet.script <<'EOF'
Window.SetBackgroundTopColor(0.094, 0.106, 0.157);
Window.SetBackgroundBottomColor(0.094, 0.106, 0.157);

wallpaper_image = Image("background.png");
ww = wallpaper_image.GetWidth();
wh = wallpaper_image.GetHeight();
sw = Window.GetWidth();
sh = Window.GetHeight();
scale = Math.Max(sw / ww, sh / wh);
wallpaper_image = wallpaper_image.Scale(ww * scale, wh * scale);
wallpaper_sprite = Sprite(wallpaper_image);
wallpaper_sprite.SetPosition((sw - wallpaper_image.GetWidth()) / 2, (sh - wallpaper_image.GetHeight()) / 2);
wallpaper_sprite.SetZ(-10000);

logo_image = Image("logo.png");
max_logo_w = sw * 0.25;
if (logo_image.GetWidth() > max_logo_w)
  logo_image = logo_image.Scale(max_logo_w, logo_image.GetHeight() * (max_logo_w / logo_image.GetWidth()));
logo_sprite = Sprite(logo_image);
logo_sprite.SetPosition(sw / 2 - logo_image.GetWidth() / 2, sh * 0.72);
logo_sprite.SetZ(100);

fun progress_callback(duration, progress)
{
  logo_sprite.SetOpacity(0.55 + 0.45 * Math.Sin(progress * 3.1415 * 2));
}
Plymouth.SetUpdateStatusFunction(progress_callback);
EOF
    '';
  in
  {
    boot.loader.systemd-boot.configurationLimit = lib.mkForce null;

    boot.plymouth.theme = lib.mkForce "sweet";
    boot.plymouth.themePackages = lib.mkForce [ sweet-plymouth ];

    services.displayManager.sddm.theme = "Sweet-sddm-v2";

    environment.systemPackages = with pkgs; [
      sweet-nova # LNF, Kvantum, Aurorae, colors, Konsole, cursors
      sweet-sddm-v2
      sweet # GTK
      candy-icons
      sweet-folders
      sweet-kde-desktop
      sweet-wallpapers
      kdePackages.qtstyleplugin-kvantum
    ];
  }
  ;
}
