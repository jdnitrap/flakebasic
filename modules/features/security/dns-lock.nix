# Send DNS through AdGuard, with a Nix exception.
{
  flake.modules.nixos."dns-lock" =
  # Force outbound DNS through AdGuard. Port 53 may go to localhost, or leave
  # the machine only as the adguardhome user (its plain-DNS fallback). Port 853
  # (DNS-over-TLS) is refused. HTTPS is left to each program.
  #
  # NixOS 26.11 forbids security.wrappers whose source is a shell script (ELF
  # only). Rebuilds therefore rely on: (1) /etc/hosts pins for cache.nixos.org,
  # (2) nix-daemon bound to a direct resolv.conf, (3) iptables allowing the
  # nix-direct group and root to query 1.1.1.1 / 9.9.9.9.

  { pkgs, lib, ... }:

  let
    # Immediate, offline undo. A firewall reload or reboot puts the lock back.
    # Lasting undo from the local keyboard: run0 nixos-rebuild switch --rollback
    restore-network = pkgs.writeShellScriptBin "restore-network" ''
      systemctl stop mitmproxy-redirect.service 2>/dev/null || true
      systemctl stop mitmproxy.service 2>/dev/null || true
      systemctl stop opensnitchd.service 2>/dev/null || true
      iptables -w -t nat -D OUTPUT -j nixos-tls-proxy 2>/dev/null || true
      iptables -w -t nat -F nixos-tls-proxy 2>/dev/null || true
      iptables -w -t nat -X nixos-tls-proxy 2>/dev/null || true
      iptables -w -D OUTPUT -j nixos-quic-reject 2>/dev/null || true
      iptables -w -F nixos-quic-reject 2>/dev/null || true
      iptables -w -X nixos-quic-reject 2>/dev/null || true
      iptables -w -D OUTPUT -j nixos-dns-lock 2>/dev/null || true
      iptables -w -F nixos-dns-lock 2>/dev/null || true
      iptables -w -X nixos-dns-lock 2>/dev/null || true
      ip6tables -w -D OUTPUT -j nixos-dns-lock 2>/dev/null || true
      ip6tables -w -F nixos-dns-lock 2>/dev/null || true
      ip6tables -w -X nixos-dns-lock 2>/dev/null || true
      echo "Proxy redirect, OpenSnitch, and the DNS lock are off until reboot or the next firewall start."
      echo "Lasting undo, from this keyboard, with no network: run0 nixos-rebuild switch --rollback"
      echo "Or pick the previous generation in the boot menu."
    '';

    # Used by nix-daemon (and allowed through the lock for nix-direct / root).
    nix-resolv = pkgs.writeText "nix-resolv.conf" ''
      nameserver 1.1.1.1
      nameserver 9.9.9.9
      options timeout:2
      options attempts:3
    '';

    # Installed by the firewall when the AdGuard user already exists, and again
    # by nixos-dns-lock.service once that user has been created at boot.
    install-dns-lock = pkgs.writeShellScriptBin "install-dns-lock" ''
      export PATH="${pkgs.iptables}/bin:${pkgs.coreutils}/bin:$PATH"
      aguid=$(id -u adguardhome 2>/dev/null || true)
      if [ -z "$aguid" ]; then
        echo "adguardhome user is not available yet; DNS lock was not installed" >&2
        exit 0
      fi
      ngid=$(${lib.getOutput "getent" pkgs.glibc}/bin/getent group nix-direct | cut -d: -f3 || true)

      allow_direct_dns() {
        family="$1"
        shift
        for ip in "$@"; do
          if [ -n "$ngid" ]; then
            "$family" -w -A nixos-dns-lock -m owner --gid-owner "$ngid" --suppl-groups -d "$ip" -p udp --dport 53 -j RETURN
            "$family" -w -A nixos-dns-lock -m owner --gid-owner "$ngid" --suppl-groups -d "$ip" -p tcp --dport 53 -j RETURN
          fi
          # root / sudo rebuilds
          "$family" -w -A nixos-dns-lock -m owner --uid-owner 0 -d "$ip" -p udp --dport 53 -j RETURN
          "$family" -w -A nixos-dns-lock -m owner --uid-owner 0 -d "$ip" -p tcp --dport 53 -j RETURN
        done
      }

      iptables -w -N nixos-dns-lock 2>/dev/null || true
      iptables -w -F nixos-dns-lock
      iptables -w -A nixos-dns-lock -o lo -j RETURN
      iptables -w -A nixos-dns-lock -m owner --uid-owner "$aguid" -p udp --dport 53 -j RETURN
      iptables -w -A nixos-dns-lock -m owner --uid-owner "$aguid" -p tcp --dport 53 -j RETURN
      allow_direct_dns iptables 1.1.1.1 9.9.9.9
      iptables -w -A nixos-dns-lock -p udp --dport 53 -j REJECT
      iptables -w -A nixos-dns-lock -p tcp --dport 53 -j REJECT
      iptables -w -A nixos-dns-lock -p udp --dport 853 -j REJECT
      iptables -w -A nixos-dns-lock -p tcp --dport 853 -j REJECT
      iptables -w -C OUTPUT -j nixos-dns-lock 2>/dev/null || iptables -w -A OUTPUT -j nixos-dns-lock

      ip6tables -w -N nixos-dns-lock 2>/dev/null || true
      ip6tables -w -F nixos-dns-lock
      ip6tables -w -A nixos-dns-lock -o lo -j RETURN
      ip6tables -w -A nixos-dns-lock -m owner --uid-owner "$aguid" -p udp --dport 53 -j RETURN
      ip6tables -w -A nixos-dns-lock -m owner --uid-owner "$aguid" -p tcp --dport 53 -j RETURN
      allow_direct_dns ip6tables 2606:4700:4700::1111 2620:fe::fe
      ip6tables -w -A nixos-dns-lock -p udp --dport 53 -j REJECT
      ip6tables -w -A nixos-dns-lock -p tcp --dport 53 -j REJECT
      ip6tables -w -A nixos-dns-lock -p udp --dport 853 -j REJECT
      ip6tables -w -A nixos-dns-lock -p tcp --dport 853 -j REJECT
      ip6tables -w -C OUTPUT -j nixos-dns-lock 2>/dev/null || ip6tables -w -A OUTPUT -j nixos-dns-lock
    '';
  in
  {
    environment.systemPackages = [ restore-network ];

    users.groups.nix-direct = {};

    # NSS "files" resolves the binary cache without AdGuard / c-ares.
    networking.hosts = {
      "151.101.1.91" = [ "cache.nixos.org" ];
      "151.101.65.91" = [ "cache.nixos.org" ];
      "151.101.129.91" = [ "cache.nixos.org" ];
      "151.101.193.91" = [ "cache.nixos.org" ];
    };

    systemd.services.nix-daemon.serviceConfig = {
      SupplementaryGroups = [ "nix-direct" ];
      BindReadOnlyPaths = [ "${nix-resolv}:/etc/resolv.conf" ];
    };

    systemd.services.nixos-dns-lock = {
      description = "Install the AdGuard DNS lock";
      after = [ "firewall.service" "adguardhome.service" ];
      wants = [ "adguardhome.service" ];
      wantedBy = [ "multi-user.target" ];
      serviceConfig = {
        Type = "oneshot";
        RemainAfterExit = true;
        ExecStart = "${install-dns-lock}/bin/install-dns-lock";
      };
    };

    networking.firewall.extraCommands = "${install-dns-lock}/bin/install-dns-lock";

    networking.firewall.extraStopCommands = ''
      iptables -w -D OUTPUT -j nixos-dns-lock 2>/dev/null || true
      iptables -w -F nixos-dns-lock 2>/dev/null || true
      iptables -w -X nixos-dns-lock 2>/dev/null || true
      ip6tables -w -D OUTPUT -j nixos-dns-lock 2>/dev/null || true
      ip6tables -w -F nixos-dns-lock 2>/dev/null || true
      ip6tables -w -X nixos-dns-lock 2>/dev/null || true
    '';
  }
;
}
