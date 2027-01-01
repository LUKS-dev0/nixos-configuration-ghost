{
  config,
  lib,
  pkgs,
  ...
}: let
  localAi = config.sys.services."user-facing".ai;
  llama = localAi.llamaServer;
in {
  options.sys.services."user-facing".ai.enable = lib.mkOption {
    type = lib.types.bool;
    default = false;
    description = "Enable local AI services.";
  };

  options.sys.services."user-facing".ai.llamaServer = {
    enable = lib.mkEnableOption "llama-server headless (OpenAI-compatible API on :11343)";

    package = lib.mkOption {
      type = lib.types.package;
      default = pkgs.llama-cpp-rocm;
      description = "llama.cpp package (ROCm build for desktop's AMD GPU).";
    };

    modelPath = lib.mkOption {
      type = lib.types.str;
      default = "/home/user/Professional/Models/35b/Qwen4-35B-A3B-GSQ-RCO-IQ3_XXS/Qwen4-35B-A3B-GSQ-RCO-IQ3_XXS-00001-of-00002.gguf";
      description = "Path to the GGUF model file. Drop a model there before enabling.";
    };

    alias = lib.mkOption {
      type = lib.types.str;
      default = "NIXA";
      description = "Model ID exposed via the API (Pi references it in models.json).";
    };

    host = lib.mkOption {
      type = lib.types.str;
      default = "127.0.0.1";
      description = "Bind address for the llama-server API.";
    };

    port = lib.mkOption {
      type = lib.types.port;
      default = 11343;
      description = "Port for the llama-server API.";
    };

    contextSize = lib.mkOption {
      type = lib.types.int;
      default = 131072;
      description = "Context size in tokens.";
    };

    contextQuantK = lib.mkOption {
      type = lib.types.str;
      default = "q8_0";
      description = "Format of K weights.";
    };

    contextQuantV = lib.mkOption {
      type = lib.types.str;
      default = "q8_0";
      description = "Format of V weights.";
    };

    gpuLayers = lib.mkOption {
      type = lib.types.int;
      default = 99;
      description = "Layers offloaded to the GPU (99 = all).";
    };

    extraArgs = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = ["-np 1" "-fa on" "--cpu-moe" "--moe-cache-mib 6144" "--lazy-mode on" "--spec-type draft-mtp" "spec-draft-n-max 2" "-b 2048" "-ub 1024" "--no-ui"];
      description = "Additional llama-server CLI flags (mirrors the old Ollama env vars).";
    };
  };

  config = {
    # --- llama.cpp ---
    # Optional always-on server; on-demand use is the CLI (see the
    # modules.terminal.llamacpp home module). Disabled by default.
    systemd.services.llama-server = lib.mkIf (localAi.enable && llama.enable && config.sys.services."user-facing".enable && config.sys.services.enable) {
      description = "llama.cpp server (OpenAI-compatible API)";
      wantedBy = ["multi-user.target"];
      wants = ["dev-dri-card1.device" "dev-dri-renderD128.device" "dev-kfd.device"];
      after = ["network.target" "dev-dri-card1.device" "dev-dri-renderD128.device" "dev-kfd.device"];

      serviceConfig = {
        ExecStart = lib.concatStringsSep " " ([
            "${llama.package}/bin/llama-server"
            "--model"
            llama.modelPath
            "--alias"
            llama.alias
            "--host"
            llama.host
            "--port"
            (toString llama.port)
            "--ctx-size"
            (toString llama.contextSize)
            "-ctk"
            llama.contextQuantK
            "-ctv"
            llama.contextQuantV
            "--n-gpu-layers"
            (toString llama.gpuLayers)
          ]
          ++ llama.extraArgs);
        StateDirectory = "llama-server";
        # Static user: the model lives under /home/user (mode 0700), which a
        # DynamicUser cannot read.
        User = "user";
        SupplementaryGroups = ["video" "render"];
        Restart = "on-failure";
      };
    };
  };
}
