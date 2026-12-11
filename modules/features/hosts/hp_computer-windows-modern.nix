# Windows Modern (Win11-like) Plasma 6 — system default for every user on hp_computer.
# Assets from Jeysef/KDE-Windows-Modern v1.2.6 + Win10OS cursors land in the store.
# Dark is the machine default via /etc/xdg + a Plasma-session oneshot for all accounts.
# Light stays installed (System Settings → Global Theme). QML applets ship; C++
# tray/icontasks plugins are skipped (need Plasma-matched builds).
{
  flake.modules.nixos."hp_computer-windows-modern" =
  { pkgs, lib, ... }:
  let
    version = "1.2.6";

    windows-modern-src = pkgs.fetchzip {
      url = "https://github.com/Jeysef/KDE-Windows-Modern/releases/download/v${version}/KDE-Windows-Modern-${version}.zip";
      # Unpacked top-level KDE-Windows-Modern-1.2.6/ (stripRoot); verified on hpcomputer dry/build
      hash = "sha256-qAMjtxrDaQ+h7uYdhMIrkZNfgZh+lQ9Cob+vCDqCWpk=";
    };

    win10os-cursors-src = pkgs.fetchFromGitHub {
      owner = "yeyushengfan258";
      repo = "Win10OS-cursors";
      # Pinned by upstream Windows Modern installer
      rev = "79d13bb90eb9346a40a2da5a1f5cb24cb919f256";
      hash = "sha256-fwnTC1jZl88orC4sBsMglmMlA2N1SlD/6qT5FBPpL4c=";
    };

    qmlApplets = [
      "org.kde.windowsmodern.digitalclock"
      "org.kde.windowsmodern.search"
      "org.kde.windowsmodern.showdesktop"
      "org.kde.windowsmodern.startmenu"
      "org.kde.windowsmodern.taskview"
    ];

    windows-modern = pkgs.stdenvNoCC.mkDerivation {
      pname = "windows-modern-plasma";
      inherit version;
      src = windows-modern-src;
      dontBuild = true;
      installPhase = ''
        runHook preInstall
        mkdir -p \
          $out/share/aurorae/themes \
          $out/share/color-schemes \
          $out/share/Kvantum \
          $out/share/plasma/desktoptheme \
          $out/share/plasma/look-and-feel \
          $out/share/plasma/layout-templates \
          $out/share/plasma/plasmoids \
          $out/share/kwin/tabbox \
          $out/share/wallpapers \
          $out/share/icons

        cp -a aurorae/. $out/share/aurorae/themes/
        cp -a color-schemes/*.colors $out/share/color-schemes/
        cp -a Kvantum/. $out/share/Kvantum/
        cp -a plasma/desktoptheme/. $out/share/plasma/desktoptheme/
        cp -a plasma/look-and-feel/. $out/share/plasma/look-and-feel/
        cp -a plasma/layout-templates/. $out/share/plasma/layout-templates/
        cp -a plasma/windowswitcher/. $out/share/kwin/tabbox/
        cp -a wallpaper/. $out/share/wallpapers/
        cp -a icons/windows-modern $out/share/icons/windows-modern

        ${lib.concatMapStringsSep "\n" (id: ''
          cp -a plasma/applets/${id} $out/share/plasma/plasmoids/${id}
        '') qmlApplets}

        runHook postInstall
      '';
      meta = {
        description = "Windows Modern Plasma 6 look-and-feel (dark + light assets)";
        homepage = "https://github.com/Jeysef/KDE-Windows-Modern";
        license = lib.licenses.gpl3Only;
        platforms = lib.platforms.linux;
      };
    };

    win10os-cursors = pkgs.stdenvNoCC.mkDerivation {
      pname = "win10os-cursors";
      version = "unstable-2020-05";
      src = win10os-cursors-src;
      dontBuild = true;
      installPhase = ''
        runHook preInstall
        mkdir -p $out/share/icons/Win10OS-cursors
        cp -a dist/. $out/share/icons/Win10OS-cursors/
        runHook postInstall
      '';
      meta = {
        description = "Win10OS X cursor theme (Windows Modern dependency)";
        homepage = "https://github.com/yeyushengfan258/Win10OS-cursors";
        license = lib.licenses.gpl3Only;
        platforms = lib.platforms.linux;
      };
    };

    applyScript = pkgs.writeShellScript "windows-modern-apply-dark" ''
      set -euo pipefail
      kc=${pkgs.kdePackages.kconfig}/bin/kwriteconfig6
      lnf=${pkgs.kdePackages.plasma-workspace}/bin/lookandfeeltool

      # Full LNF apply when a Plasma session is up (layouts, colors, widgets).
      if [ -x "$lnf" ] && [ -n "''${DISPLAY:-}''${WAYLAND_DISPLAY:-}" ]; then
        "$lnf" -a org.kde.windowsmodern.dark 2>/dev/null || true
      fi

      "$kc" --file kdeglobals --group KDE --key LookAndFeelPackage org.kde.windowsmodern.dark
      "$kc" --file kdeglobals --group General --key ColorScheme WindowsModernDark
      "$kc" --file kdeglobals --group KDE --key widgetStyle kvantum-dark
      "$kc" --file kdeglobals --group Icons --key Theme windows-modern
      "$kc" --file kcminputrc --group Mouse --key cursorTheme Win10OS-cursors
      "$kc" --file plasmarc --group Theme --key name Windows-modern-dark
      "$kc" --file kwinrc --group org.kde.kdecoration2 --key library org.kde.kwin.aurorae
      "$kc" --file kwinrc --group org.kde.kdecoration2 --key theme __aurorae__svg__windows-modern-dark-aurorae
      "$kc" --file kwinrc --group WindowSwitcher --key LayoutName org.kde.windowsmodern.alttab

      mkdir -p "$HOME/.config/Kvantum"
      printf '%s\n' '[General]' 'theme=Windows-modernDark' > "$HOME/.config/Kvantum/kvantum.kvconfig"

      "$kc" --file plasma-org.kde.plasma.desktop-appletsrc \
        --group 'Containments][1][Wallpaper][org.kde.image][General]' \
        --key Image "file:///run/current-system/sw/share/wallpapers/Windows-modern" || true
    '';
  in
  {
    environment.systemPackages = [
      windows-modern
      win10os-cursors
      pkgs.kdePackages.qtstyleplugin-kvantum
    ];

    # Machine-wide KDE defaults (every account inherits these unless overridden).
    environment.etc = {
      "xdg/kdeglobals".text = ''
        [General]
        ColorScheme=WindowsModernDark

        [Icons]
        Theme=windows-modern

        [KDE]
        LookAndFeelPackage=org.kde.windowsmodern.dark
        widgetStyle=kvantum-dark
      '';
      "xdg/plasmarc".text = ''
        [Theme]
        name=Windows-modern-dark
      '';
      "xdg/kwinrc".text = ''
        [org.kde.kdecoration2]
        library=org.kde.kwin.aurorae
        theme=__aurorae__svg__windows-modern-dark-aurorae

        [WindowSwitcher]
        LayoutName=org.kde.windowsmodern.alttab
      '';
      "xdg/kcminputrc".text = ''
        [Mouse]
        cursorTheme=Win10OS-cursors
      '';
      "xdg/Kvantum/kvantum.kvconfig".text = ''
        [General]
        theme=Windows-modernDark
      '';
    };

    # Apply Dark LNF for whoever starts a Plasma session (Admin, John, …).
    systemd.user.services.windows-modern-theme = {
      description = "Apply Windows Modern Dark as the Plasma look-and-feel";
      wantedBy = [ "graphical-session.target" ];
      after = [ "graphical-session-pre.target" ];
      partOf = [ "graphical-session.target" ];
      serviceConfig = {
        Type = "oneshot";
        RemainAfterExit = true;
        ExecStart = "${applyScript}";
      };
    };
  }
  ;
}
