{
  pkgs,
  config,
  lib,
  ...
}: let
  cfg = config.modules.terminal.starship;
in {
  options.modules.terminal.starship = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Enable starship";
    };
  };

  config = lib.mkIf cfg.enable {
    programs.starship = {
      enable = true;
      enableZshIntegration = true;

      settings = {
        add_newline = true;

        format = "[┌|](fg:#121212 bg:#efefef)$hostname$time$directory$cmd_duration\${custom.ifNoGit}\${custom.ifGit}$git_branch$line_break[└──](fg:#121212 bg:#efefef)\${custom.privileges}[>](fg:#121212 bg:#efefef)[](fg:#efefef bg:#b1b1b1)[](fg:#b1b1b1 bg:#7e7e7e)[](fg:#7e7e7e bg:#545454)[](fg:#545454 bg:#323232)[](fg:#323232 bg:#202020)\${custom.zvmode} ";

        custom.ifGit = {
          # powerline transition directory → git, only inside a git repo
          when = "git rev-parse --is-inside-work-tree >/dev/null 2>&1";
          format = "[](fg:#545454 bg:#222222)";
          shell = ["sh" "--norc"];
          disabled = false;
        };

        custom.ifNoGit = {
          # end cap when there's no git segment to hand off to
          when = "! git rev-parse --is-inside-work-tree >/dev/null 2>&1";
          format = "[](fg:#545454)";
          shell = ["sh" "--norc"];
          disabled = false;
        };

        time = {
          time_format = "%F";
          format = "[ $time](fg:#121212 bg:#b1b1b1)[](fg:#b1b1b1 bg:#7e7e7e)";
          disabled = false;
        };

        hostname = {
          ssh_only = false;
          format = "[@$hostname](fg:#121212 bg:#efefef)[](fg:#efefef bg:#b1b1b1)";
        };

        directory = {
          substitutions = {
            "nixos/home" = "NixHM";
            "nixos/system" = "NixSys";
            "nixos/hosts" = "NixHosts";
          };

          home_symbol = "󰜥 ";
          truncation_length = 4;
          truncate_to_repo = true;
          format = "[  $path](fg:#121212 bg:#7e7e7e)[](fg:#7e7e7e bg:#545454)";
        };

        git_branch = {
          symbol = "";
          format = "[ $symbol $branch ](fg:#e0e0e0 bg:#222222)[](fg:#222222)";
        };

        nix_shell = {
          symbol = "󱄅";
          pure_msg = "pure";
          impure_msg = "impure";
          format = "[$symbol $state]";
        };

        cmd_duration = {
          min_time = 0;
          format = "[ $duration](fg:#121212 bg:#545454)";
        };

        # Vi mode indicator, driven by $ZVM_MODE_SEGMENT from zsh. Starship's didn't read ZVM, only the basic ZSH one.
        # $output is the raw mode letter (N/I/V/R) from zsh.
        custom.zvmode = {
          command = "printf '%s' \"\$ZVM_MODE_SEGMENT\"";
          when = "true";
          shell = ["sh" "--norc"];
          format = "[ $output ](bold fg:#efefef bg:#202020)[](bold fg:#202020)";
          disabled = false;
        };

        custom.privileges = {
          command = "sudo -n true 2>/dev/null && echo '#' || echo '$'";
          when = "true";
          shell = ["sh" "--norc"];
          format = "[$output](fg:#121212 bg:#efefef)";
        };
      };
    };
  };
}
