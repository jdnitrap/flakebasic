# Design B secrets sidecar on zenbook — machines pull named secrets over Tailscale
# after join. Stock nixos-manager has no machine secrets API; this sits beside it.
#
# Store layout (root-only):
#   /var/lib/fleet-secrets/tokens/<hostname>          # one-line bearer (often the report token)
#   /var/lib/fleet-secrets/secrets/common/<name>
#   /var/lib/fleet-secrets/secrets/hosts/<hostname>/<name>
#
# API (mesh): GET /v1/secrets  Authorization: Bearer <token>
#             GET /v1/secrets/<name>
#             GET /health
{
  flake.modules.nixos."fleet-secrets-sidecar" =
    { pkgs, lib, config, ... }:
    let
      server = pkgs.writeShellApplication {
        name = "fleet-secrets-sidecar";
        runtimeInputs = [ pkgs.python3 ];
        text = ''
          exec ${pkgs.python3}/bin/python3 ${./fleet-secrets-sidecar/server.py} "$@"
        '';
      };
      cfg = config.services.fleet-secrets-sidecar;
    in
    {
      options.services.fleet-secrets-sidecar = {
        enable = lib.mkEnableOption "Design B fleet secrets sidecar (mesh pull)";
        listen = lib.mkOption {
          type = lib.types.str;
          default = "0.0.0.0";
          description = "Bind address. Prefer firewall limited to tailscale0.";
        };
        port = lib.mkOption {
          type = lib.types.port;
          default = 8081;
        };
        storeDir = lib.mkOption {
          type = lib.types.path;
          default = "/var/lib/fleet-secrets";
        };
        openFirewall = lib.mkOption {
          type = lib.types.bool;
          default = true;
          description = "Open the port only on the Tailscale interface.";
        };
      };

      # Feature listed on a computer ⇒ sidecar on (no extra toggle needed).
      config = lib.mkMerge [
        { services.fleet-secrets-sidecar.enable = lib.mkDefault true; }
        (lib.mkIf cfg.enable {
        users.users.fleet-secrets = {
          isSystemUser = true;
          group = "fleet-secrets";
          description = "Design B fleet secrets sidecar";
        };
        users.groups.fleet-secrets = { };

        systemd.services.fleet-secrets-sidecar = {
          description = "Fleet secrets sidecar (Design B over Tailscale)";
          after = [
            "network-online.target"
            "tailscaled.service"
          ];
          wants = [ "network-online.target" ];
          wantedBy = [ "multi-user.target" ];
          serviceConfig = {
            ExecStartPre = "${pkgs.coreutils}/bin/mkdir -p ${cfg.storeDir}/tokens ${cfg.storeDir}/secrets/common ${cfg.storeDir}/secrets/hosts";
            ExecStart = "${lib.getExe server} --store ${cfg.storeDir} --listen ${cfg.listen} --port ${toString cfg.port}";
            Restart = "on-failure";
            RestartSec = "5s";
            User = "fleet-secrets";
            Group = "fleet-secrets";
            StateDirectory = "fleet-secrets";
            NoNewPrivileges = true;
            ProtectSystem = "strict";
            ProtectHome = true;
            PrivateTmp = true;
            ReadWritePaths = [ cfg.storeDir ];
          };
        };

        networking.firewall.interfaces.tailscale0.allowedTCPPorts = lib.mkIf cfg.openFirewall [
          cfg.port
        ];

        environment.systemPackages = [ server ];
      })
      ];
    };
}
