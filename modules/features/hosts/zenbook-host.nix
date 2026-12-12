# ASUS Zenbook 14 UM3406GA — BT soft-block unblock, Wi-Fi power save off.
# MediaTek MT7922: Wi-Fi power save off (avoids "link timed out" drops).
# Power profiles: GNOME + power-profiles-daemon (no asusd).
{
  flake.modules.nixos."zenbook-host" =
  { config, pkgs, lib, ... }:

  {
    networking.networkmanager.wifi.powersave = false;

    # Hard-off Hermes/Ollama so a stale feature list cannot bring back the
    # boot hang (model oneshot). AdGuard is on via computers.nix; duckduckgo
    # list runs after multi-user.
    services.ollama.enable = lib.mkForce false;
    systemd.services.ollama-hermes-models.enable = lib.mkForce false;
    systemd.services.ollama-model-loader.enable = lib.mkForce false;

    # No asusd / asusctl — GNOME power-profiles-daemon owns power modes.
    services.asusd.enable = lib.mkForce false;

    # Let user John run nix develop / rust-overlay builds (bind-mount resolv.conf
    # fails under strict sandbox; --option sandbox false is ignored for untrusted users).
    # Needed for vault RustOS pure rust-overlay pin. Revisit sandbox later.
    nix.settings.trusted-users = [ "root" "John" ];
    nix.settings.sandbox = "relaxed";

    systemd.services.rfkill-unblock-bluetooth = {
      description = "Unblock ASUS Bluetooth rfkill soft-block";
      wantedBy = [ "multi-user.target" ];
      after = [ "systemd-rfkill.service" "bluetooth.service" ];
      serviceConfig = {
        Type = "oneshot";
        RemainAfterExit = true;
        ExecStart = pkgs.writeShellScript "rfkill-unblock-bluetooth" ''
          set -euo pipefail
          ${pkgs.util-linux}/bin/rfkill unblock bluetooth || true
          ${pkgs.util-linux}/bin/rfkill list | ${pkgs.gnugrep}/bin/grep -qi 'asus-bluetooth' && \
            ${pkgs.util-linux}/bin/rfkill unblock asus-bluetooth || true
        '';
      };
    };
  }
;
}
