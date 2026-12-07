# Ollama on the iGPU (Vulkan). Caps keep RAM use sane on 30 GiB laptops.
{
  flake.modules.nixos."local-ai" =
  { config, pkgs, lib, ... }:

  {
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
  }
;
}
