# ASUS Zenbook 14 UM3406GA — asusd charge limit, BT soft-block unblock, asusctl.
# MediaTek MT7922: Wi-Fi power save off (avoids "link timed out" drops).
{
  flake.modules.nixos."zenbook-host" =
  { config, pkgs, lib, ... }:

  {
    networking.networkmanager.wifi.powersave = false;

    # Hard-off: commenting features in computers.nix is not enough if an old
    # generation or stale rebuild still pulls hermes/adguard. These mkForce
    # lines keep zenbook boot free of the 2-min ollama-hermes-models oneshot
    # and AdGuard boot DNS fetches.
    services.ollama.enable = lib.mkForce false;
    services.adguardhome.enable = lib.mkForce false;
    # LACT also ships After=multi-user + WantedBy=multi-user; keep it off here.
    services.lact.enable = lib.mkForce false;
    systemd.services.ollama-hermes-models.enable = lib.mkForce false;
    systemd.services.ollama-model-loader.enable = lib.mkForce false;
    systemd.services.adguard-duckduckgo-list.enable = lib.mkForce false;
    systemd.services.adguard-duckduckgo-list.wantedBy = lib.mkForce [ ];
    systemd.services.nixos-dns-lock.enable = lib.mkForce false;
    systemd.services.lactd.enable = lib.mkForce false;

    # Let user John run nix develop / rust-overlay builds (bind-mount resolv.conf
    # fails under strict sandbox; --option sandbox false is ignored for untrusted users).
    # Needed for vault RustOS pure rust-overlay pin. Revisit sandbox later.
    nix.settings.trusted-users = [ "root" "John" ];
    nix.settings.sandbox = "relaxed";

    environment.systemPackages = with pkgs; [ asusctl ];

    services.asusd.enable = true;
    systemd.services.asusd.wantedBy = [ "multi-user.target" ];
    services.asusd.asusdConfig.text = ''
      (
          charge_control_end_threshold: 80,
          base_charge_control_end_threshold: 80,
          disable_nvidia_powerd_on_battery: true,
          ac_command: "",
          bat_command: "",
          platform_profile_linked_epp: true,
          platform_profile_on_battery: Quiet,
          change_platform_profile_on_battery: true,
          platform_profile_on_ac: Performance,
          change_platform_profile_on_ac: true,
          profile_quiet_epp: Power,
          profile_balanced_epp: BalancePower,
          profile_custom_epp: Performance,
          profile_performance_epp: Performance,
          ac_profile_tunings: {
              Performance: (
                  enabled: false,
                  group: {},
              ),
          },
          dc_profile_tunings: {},
          armoury_settings: {},
      )
    '';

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
