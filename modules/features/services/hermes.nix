# Combined Hermes + Ollama stack for a host rebuild from scratch.
# - Ollama (Vulkan iGPU) configured as a system unit, but not started at boot
# - hermes-agent CLI from NousResearch flake
# - `hermes` wrapper: start ollama if needed, ensure models, then run Hermes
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
      ollamaPkg = config.services.ollama.package;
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

      # Terminal entrypoint: bring up Ollama on demand, then Hermes.
      hermesWrapped = pkgs.writeShellApplication {
        name = "hermes";
        runtimeInputs = [
          pkgs.curl
          pkgs.gnugrep
          pkgs.gawk
          pkgs.systemd
          ollamaPkg
        ];
        text = ''
          set -euo pipefail
          export OLLAMA_HOST="''${OLLAMA_HOST:-127.0.0.1:11434}"

          if ! curl -sf --max-time 1 "http://$OLLAMA_HOST/api/tags" >/dev/null; then
            echo "hermes: starting ollama.service..."
            systemctl start ollama.service
            for _ in $(seq 1 60); do
              if curl -sf --max-time 1 "http://$OLLAMA_HOST/api/tags" >/dev/null; then
                break
              fi
              sleep 0.5
            done
            curl -sf --max-time 2 "http://$OLLAMA_HOST/api/tags" >/dev/null || {
              echo "hermes: ollama did not become ready on $OLLAMA_HOST" >&2
              exit 1
            }
          fi

          have=$(ollama list | awk 'NR>1 {print $1}')
          for m in ${lib.escapeShellArgs models}; do
            if printf '%s\n' "$have" | grep -Fxq "$m"; then
              :
            else
              echo "hermes: pulling missing model $m"
              ollama pull "$m"
            fi
          done

          exec ${hermesPkg}/bin/hermes "$@"
        '';
      };
    in
    {
      services.ollama = {
        enable = true;
        package = pkgs.ollama-vulkan;
        host = "127.0.0.1";
        port = 11434;
        # Models are ensured by the hermes wrapper, not at boot.
        loadModels = [ ];
        environmentVariables = {
          OLLAMA_CONTEXT_LENGTH = "65536";
          OLLAMA_KEEP_ALIVE = "30m";
          OLLAMA_IGPU_ENABLE = "1";
          OLLAMA_MAX_LOADED_MODELS = "1";
          OLLAMA_NUM_PARALLEL = "1";
        };
      };

      # Install the unit and models dir, but do not start Ollama at boot.
      systemd.services.ollama.wantedBy = lib.mkForce [ ];

      users.users.John.extraGroups = [ "render" ];

      environment.systemPackages = [
        (lib.hiPrio hermesWrapped)
        hermesPkg
        ollamaPkg
      ];

      home-manager.users.John = {
        home.file.".hermes/config.yaml".text = hermesConfig;
        # hiPrio wrapper wins over hermesPkg’s bare `hermes` on PATH.
        home.packages = [
          (lib.hiPrio hermesWrapped)
          hermesPkg
        ];
      };
    };
}
