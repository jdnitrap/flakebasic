# HM prefs for katana (Plasma / MSI Katana 15). Other Plasma hosts get their own host-*-setup.
# Shared shell/git/editors come from everyComputer (John). Katana-only desktop prefs live here.
# Folded from the previous /etc/nixos admin Home Manager block.
{
  flake.modules.nixos."host-katana-setup" =
  { pkgs, lib, ... }:

  {
    # Prefer HM Firefox on this host
    programs.firefox.enable = lib.mkForce false;

    home-manager.users.John = { pkgs, config, lib, ... }: {
      # Plasma daily driver prefers Kate; shared home-editors defaults to micro elsewhere
      home.sessionVariables = {
        EDITOR = lib.mkForce "kate";
        VISUAL = lib.mkForce "kate";
        TERMINAL = "konsole";
      };

      xdg.enable = true;
      xdg.userDirs = {
        enable = true;
        createDirectories = true;
      };
      fonts.fontconfig.enable = true;

      home.packages = with pkgs; [
        kdePackages.plasma-browser-integration
        zoxide
      ];

      # Katana overrides shared home-shell aliases (mkForce avoids HM merge conflicts)
      programs.bash = {
        shellAliases = {
          ls = lib.mkForce "eza --icons";
          ll = lib.mkForce "eza -l --icons --git";
          la = lib.mkForce "eza -la --icons --git";
          cat = lib.mkForce "bat --paging=never";
          grep = lib.mkForce "rg";
          tree = "eza --tree --icons";
          cd = "z";
          ".." = "cd ..";
          g = "git";
          gs = "git status -sb";
          gd = "git diff";
          gc = "git commit";
          gp = "git push";
          gl = "git pull";
          open = "xdg-open";
          rebuild-boot = "sudo nixos-rebuild boot --flake \"/home/John/Sync Obsidian/Nixos/Flakes/flakebasic#katana\"";
          rebuild-switch = "sudo nixos-rebuild switch --flake \"/home/John/Sync Obsidian/Nixos/Flakes/flakebasic#katana\"";
        };
        bashrcExtra = lib.mkAfter ''
          eval "$(zoxide init bash)"
          eval "$(fzf --bash)" 2>/dev/null || true
        '';
      };

      programs.firefox = {
        enable = true;
        policies = {
          DisableTelemetry = true;
          ExtensionSettings = {
            "plasma-browser-integration@kde.org" = {
              installation_mode = "force_installed";
              install_url = "https://addons.mozilla.org/firefox/downloads/latest/plasma-integration/latest.xpi";
            };
          };
        };
      };

      # Sweet global theme + magenta accent + Night Color + Spectacle shortcuts.
      # Themes themselves ship via katana-sweet (sweet-kde-global); this applies them for John.
      home.activation.plasmaQoL = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
        kc=${pkgs.kdePackages.kconfig}/bin/kwriteconfig6
        lnf=${pkgs.kdePackages.plasma-workspace}/bin/lookandfeeltool

        # sweet-nova LNF id is com.github.eliverlara.sweet
        if [ -x "$lnf" ]; then
          $lnf -a com.github.eliverlara.sweet 2>/dev/null \
            || $lnf -a Sweet 2>/dev/null \
            || true
        fi

        $kc --file kdeglobals --group KDE --key LookAndFeelPackage com.github.eliverlara.sweet
        $kc --file kdeglobals --group General --key ColorScheme Sweet
        $kc --file kdeglobals --group KDE --key widgetStyle kvantum
        $kc --file kdeglobals --group Icons --key Theme candy-icons
        $kc --file kcminputrc --group Mouse --key cursorTheme Sweet-cursors
        $kc --file plasmarc --group Theme --key name Sweet
        $kc --file kwinrc --group org.kde.kdecoration2 --key library org.kde.kwin.aurorae
        $kc --file kwinrc --group org.kde.kdecoration2 --key theme __aurorae__svg__Sweet-Dark

        # Prefer Sweet Kvantum skin when present
        mkdir -p "$HOME/.config/Kvantum"
        if [ ! -f "$HOME/.config/Kvantum/kvantum.kvconfig" ]; then
          printf '%s\n' '[General]' 'theme=Sweet' > "$HOME/.config/Kvantum/kvantum.kvconfig"
        fi

        # Default desktop wallpaper (Sweet-space from sweet-wallpapers package)
        $kc --file plasma-org.kde.plasma.desktop-appletsrc \
          --group 'Containments][1][Wallpaper][org.kde.image][General]' \
          --key Image "file:///run/current-system/sw/share/wallpapers/Sweet-space"

        # Konsole Sweet color (from sweet-nova)
        $kc --file konsolerc --group 'Desktop Entry' --key DefaultProfile Sweet.profile
        mkdir -p "$HOME/.local/share/konsole"
        if [ ! -f "$HOME/.local/share/konsole/Sweet.profile" ]; then
          printf '%s\n' '[Appearance]' 'ColorScheme=Sweet' '[General]' 'Name=Sweet' 'Parent=FALLBACK/' \
            > "$HOME/.local/share/konsole/Sweet.profile"
        fi

        # Magenta accent #C50ED2 (197,14,210)
        $kc --file kdeglobals --group Colors:Button --key DecorationFocus "197,14,210"
        $kc --file kdeglobals --group Colors:Button --key DecorationHover "197,14,210"
        $kc --file kdeglobals --group Colors:Selection --key BackgroundNormal "197,14,210"
        $kc --file kdeglobals --group Colors:Selection --key DecorationFocus "197,14,210"
        $kc --file kdeglobals --group Colors:Selection --key DecorationHover "197,14,210"

        $kc --file kwinrc --group NightColor --key Active true
        $kc --file kwinrc --group NightColor --key Mode Times
        $kc --file kwinrc --group NightColor --key EveningBeginFixed 19:00
        $kc --file kwinrc --group NightColor --key MorningBeginFixed 07:00
        $kc --file kwinrc --group NightColor --key NightTemperature 4500

        $kc --file kglobalshortcutsrc --group services/org.kde.spectacle.desktop \
          --key _launch "Print,none,Launch Spectacle"
        $kc --file kglobalshortcutsrc --group services/org.kde.spectacle.desktop \
          --key RectangularRegionScreenShot "Print,none,Take Rectangular Region Screenshot"
        $kc --file kglobalshortcutsrc --group services/org.kde.spectacle.desktop \
          --key FullScreenScreenShot "Meta+Print,none,Take Full Screen Screenshot"
      '';
    };
  }
  ;
}
