{
  lib,
  config,
  pkgs,
  host,
  ...
}: let
  cfg = config.modules.terminal.pi;
in {
  options.modules.terminal.pi = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Enables the Pi Coding Agent";
    };
  };

  config = lib.mkIf cfg.enable {
    home.packages = with pkgs; [
      nodejs
      python3
      gh
      mcp-nixos
      # Exporting QMD, since it isn't packaged
      (pkgs.writeShellScriptBin "qmd" ''
        exec "$HOME/.pi/agent/npm/node_modules/@tobilu/qmd/bin/qmd" "$@"
      '')
    ];

    programs.pi-coding-agent = {
      enable = true;

      settings = {
        # desktop runs the local llama-cpp model; everything else uses deepseek
        defaultProvider =
          if host.hostName == "desktop"
          then "llamacpp"
          else "opencode-go";
        defaultModel =
          if host.hostName == "desktop"
          then "NIXA"
          else "deepseek-v4.1-flash";
        extensions = [
          "-builtin:mcp"
        ];
        compaction = {
          enabled = true;
          keepRecentTokens = 8000;
        };
        codemode.mode = "on";
        showCacheMissNotices = true;

        defaultThinkingLevel = "high";
        thinkingBudgets = {
          minimal = 512;
          low = 1024;
          medium = 4096;
          high = 16384;
          maximum = 32768;
        };

        # All chat models from the bundled opencode-go catalog, plus the
        # local NIXA fallback.
        enabledModels = [
          "opencode-go/*"
          "llamacpp/NIXA"
        ];

        packages = [
          "npm:pi-web-access"
          "npm:@juicesharp/rpiv-ask-user-question"
          "npm:@juicesharp/rpiv-todo"
          "npm:cc-safety-net"
          "npm:@tobilu/qmd"
          "npm:pi-lens"
          "npm:pi-memory"
          "npm:pi-cache-optimizer"
          "npm:pi-context-view"
          "npm:pi-mcp-adapter"
        ];
      };
    };

    home.file = {
      ".pi/agent/skills".source = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/.config/nixos/home/resources/pi-coding-agent/skills";
      ".pi/agent/extensions".source = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/.config/nixos/home/resources/pi-coding-agent/extensions";
      ".pi/agent/MEMORY.md".source = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/.config/nixos/home/resources/pi-coding-agent/MEMORY.md";

      # MCP server sources don't change much
      ".pi/agent/mcp.json".text = builtins.toJSON {
        mcpServers.nixos = {
          command = "mcp-nixos";
          description = "Search NixOS packages, Home Manager options, and channel info";
        };
      };

      # Local provider + the summarizer the compaction chain resolves by id.
      # opencode-go is a bundled provider, so it needs no entry here.
      ".pi/agent/models.json".text = builtins.toJSON {
        providers = {
          # llama.cpp (llama-server); IDs stay the old Ollama names via
          # --alias so model references elsewhere remain valid.
          llamacpp = {
            api = "openai-completions";
            apiKey = "llamacpp";
            baseUrl = "http://127.0.0.1:11343/v1";
            models = [
              {
                id = "NIXA";
                _launch = true;
                contextWindow = 81962;
                input = ["text" "image"];
                reasoning = true;
              }
            ];
          };
          opencode-go = {
            compat = {
              sendSessionAffinityHeaders = true;
            };
          };
        };
      };
    };
  };
}
