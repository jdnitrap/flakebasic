# Combined Hermes + Ollama stack for a host rebuild from scratch.
# - Ollama (Vulkan iGPU) with 64K context (Hermes-friendly)
# - hermes-agent CLI from NousResearch flake
# - oneshot pulls the models currently used on zenbook (skip if already present)
# - John’s Hermes config points at local Ollama (gpt-oss:20b default)
#
# Enable with features.hermes on a host (zenbook). Do not also need local-ai
# unless you want Ollama without Hermes on another machine.
{
  flake.modules.nixos."hermes" =
    {
      inputs,
      config,
      pkgs,
      lib,
      ...
    }:
    let
      system = pkgs.stdenv.hostPlatform.system;
      hermesPkg = inputs.hermes-agent.packages.${system}.default;
      ollamaBin = "${config.services.ollama.package}/bin/ollama";
      models = [
        "gpt-oss:20b"
        "qwen3.5:9b"
        "gemma4:12b"
        "gemma4:e4b"
      ];
      hermesConfig = ''
        model:
          provider: custom
          default: gpt-oss:20b
          base_url: http://127.0.0.1:11434/v1
          context_length: 65536
          ollama_num_ctx: 65536
        telemetry:
          shared_metrics:
            enabled: false
            send: false
            offer_version: 2
        display:
          platforms:
            cli:
              show_reasoning: true
      '';
      pullScript = pkgs.writeShellScript "ollama-ensure-hermes-models" ''
        set -euo pipefail
        export OLLAMA_HOST="''${OLLAMA_HOST:-127.0.0.1:11434}"
        # HTTP readiness is more reliable at boot than `ollama list` (CLI can fail
        # while the daemon is already serving /api/tags).
        for i in $(seq 1 60); do
          if ${pkgs.curl}/bin/curl -sf --max-time 2 "http://$OLLAMA_HOST/api/tags" >/dev/null; then
            break
          fi
          sleep 2
        done
        ${pkgs.curl}/bin/curl -sf --max-time 2 "http://$OLLAMA_HOST/api/tags" >/dev/null || {
          echo "ollama daemon not ready on $OLLAMA_HOST" >&2
          exit 1
        }
        have=$(${ollamaBin} list | awk 'NR>1 {print $1}')
        for m in ${lib.escapeShellArgs models}; do
          if echo "$have" | grep -Fxq "$m"; then
            echo "ollama: already have $m"
          else
            echo "ollama: pulling $m"
            ${ollamaBin} pull "$m"
          fi
        done
      '';
    in
    {
      # --- Ollama (same role as local-ai; hermes is the full stack) ---
      services.ollama = {
        enable = true;
        package = pkgs.ollama-vulkan;
        host = "127.0.0.1";
        port = 11434;
        environmentVariables = {
          OLLAMA_CONTEXT_LENGTH = "65536";
          OLLAMA_KEEP_ALIVE = "30m";
          OLLAMA_IGPU_ENABLE = "1";
          OLLAMA_MAX_LOADED_MODELS = "1";
          OLLAMA_NUM_PARALLEL = "1";
        };
      };

      users.users.John.extraGroups = [ "render" ];

      environment.systemPackages = [
        hermesPkg
        config.services.ollama.package
      ];

      # Pull models after boot is up. WantedBy multi-user alone would block graphical
      # until pulls finish (or until a failed readiness wait ends ~2 min).
      systemd.services.ollama-hermes-models = {
        description = "Ensure Ollama models used by Hermes are present";
        after = [
          "multi-user.target"
          "ollama.service"
          "network-online.target"
        ];
        wants = [
          "ollama.service"
          "network-online.target"
        ];
        wantedBy = [ "multi-user.target" ];
        serviceConfig = {
          Type = "oneshot";
          RemainAfterExit = true;
          # Large pulls must not abort mid-download on a short default timeout.
          TimeoutStartSec = "2h";
          ExecStart = "${pullScript}";
        };
      };

      # Hermes → local Ollama (managed for John so a reinstall is automatic).
      home-manager.users.John = {
        home.file.".hermes/config.yaml".text = hermesConfig;
        home.packages = [ hermesPkg ];
      };
    };
}
