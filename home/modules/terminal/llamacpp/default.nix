# llama.cpp (ROCm) + HuggingFace downloader — replaces Ollama.
# GGUFs live in ~/Models/gguf; models are run either on demand:
#   llama-server -m ~/Models/gguf/<file>.gguf --alias <name> ...
# or via the optional always-on localAi.llamaServer system service.
{
  lib,
  config,
  pkgs,
  ...
}: let
  cfg = config.modules.terminal.llamacpp;
in {
  options.modules.terminal.llamacpp = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Enable llama.cpp (ROCm) and the HuggingFace CLI";
    };

    modelsDir = lib.mkOption {
      type = lib.types.str;
      default = "Models/gguf";
      description = "GGUF directory under the home directory";
    };
  };

  config = lib.mkIf cfg.enable {
    home.packages = with pkgs; [
      llama-cpp-rocm
      huggingface-cli
    ];

    home.activation.createModelsDir = lib.hm.dag.entryAfter ["writeBoundary"] ''
      mkdir -p "${config.home.homeDirectory}/${cfg.modelsDir}"
    '';
  };
}
