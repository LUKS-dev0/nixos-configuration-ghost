{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.modules.ui.waybar;
in {
  options.modules.ui.waybar = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Enables Waybar";
    };

    powerSaving = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Lower polling intervals and show battery indicator for laptops.";
    };
  };

  config = lib.mkIf cfg.enable {
    home.packages = [pkgs.playerctl];

    programs.waybar = {
      enable = true;

      settings = {
        mainBar = {
          layer = "top";
          position = "top";
          margin-top = 8;
          margin-bottom = 8;
          margin-right = 8;
          margin-left = 8;

          modules-left = ["image" "hyprland/workspaces" "custom/mpris"];
          modules-center = ["clock"];
          modules-right =
            ["network" "hyprland/language" "cpu" "memory" "disk"]
            ++ lib.optionals cfg.powerSaving ["battery"];
          "hyprland/workspaces" = {
            all-outputs = true;
            format = "{icon} ┃ {windows}";
            format-icons = {
              "1" = "I";
              "2" = "II";
              "3" = "III";
              "4" = "IV";
              "5" = "V";
              "6" = "VI";
              "7" = "VII";
              "8" = "VIII";
              "9" = "IX";
              "0" = "X";
            };
            icon-size = 200;
            format-window-separator = " ";
            window-rewrite-default = " ";
            window-rewrite = {
              # Terminal stuff
              "class<alacritty> title<.*nvim.*>" = "";
              "class<alacritty> title<.*man.*>" = "󱗖 ";
              "class<alacritty> title<aerc>" = "󰶊 ";
              "class<alacritty> title<.*ollama.*>" = " ";
              "class<alacritty> title<.*π.*>" = " ";
              "class<alacritty> title<alacritty>" = "";

              # GUI Apps
              "class<discord>" = " ";
              "class<steam>" = "󰓓 ";
              "class<librewolf>" = " ";
              "class<librewolf> title<.*Codeberg.org.*>" = " ";
              "class<librewolf> title<.*GitHub.com.*>" = "󰊤 ";
              "class<librewolf> title<.*YouTube.*>" = " ";
              "class<librewolf> title<.*Reddit.com.*>" = "󰑍 ";
              "title<.*QEMU/KVM.*>" = " ";
              "title<Virtual Machine Manager>" = " ";
              "class<com.github.wwmm.easyeffects>" = "󰺢 ";
              "class<org.pulseaudio.pavucontrol>" = "󱄠 ";
              "class<feishin>" = "󰀥 ";
            };
          };

          "hyprland/language" = {
            format = "󰌌 │ {}";
            "format-en" = "US";
            "format-cs" = "CZ";
          };

          image = {
            path = ../../../resources/icons/nix-snowflake-monov2.png;
            size = 28;
            interval = 3600;
          };

          clock = {
            interval =
              if cfg.powerSaving
              then 30
              else 1;
            format =
              if cfg.powerSaving
              then "  {:%H:%M\n%Y-%m-%d}"
              else " {:%H:%M:%S\n%Y-%m-%d}";
            timezone = "UTC";
          };

          network = {
            format-wifi = "󰤨  {bandwidthDownBits} │ {bandwidthUpBits}";
            format-ethernet = "󰈀  {bandwidthDownBits} │ {bandwidthUpBits}";
            format-disconnected = "󰤭  Offline";
            interval =
              if cfg.powerSaving
              then 15
              else 1;
          };

          cpu = {
            format = "  {usage}% │ {avg_frequency} GHz";
            interval =
              if cfg.powerSaving
              then 15
              else 2;
          };
          memory = {
            format = "  {used} GiB / {total} GiB";
            interval =
              if cfg.powerSaving
              then 15
              else 1;
          };
          "custom/mpris" = {
            exec = ''
              case $(${pkgs.playerctl}/bin/playerctl --player=feishin,mpv,%any status 2>/dev/null) in
                Playing)
                  ${pkgs.playerctl}/bin/playerctl --player=feishin,mpv,%any metadata \
                    --format '{{ artist }} : {{ title }} | {{ duration(position)}}: {{ duration(mpris:length)}}' | sed 's/^/▶ /'
                  ;;
                Paused)
                  echo "⏸"
                  ;;
                *)
                  echo ""
                  ;;
              esac
            '';
            exec-if = ''${pkgs.playerctl}/bin/playerctl --player=feishin,mpv,%any status > /dev/null 2>&1'';
            interval =
              if cfg.powerSaving
              then 10
              else 2;
            on-click = ''${pkgs.playerctl}/bin/playerctl --player=Feishin play-pause'';
          };

          disk = {
            format = "  {specific_used:0.1f} TiB / {specific_total:0.1f} TiB";
            interval =
              if cfg.powerSaving
              then 180
              else 10;
            paths = ["/"];
            unit = "TiB";
          };

          battery = {
            interval = 30;
            states = {
              warning = 25;
              critical = 10;
            };
            format = "{icon}  {capacity}%";
            format-charging = "󰂄  {capacity}%";
            format-plugged = "󰚥  {capacity}%";
            format-icons = ["󰂎" "󰁺" "󰁻" "󰁼" "󰁽" "󰁾" "󰁿" "󰂀" "󰂁" "󰂂" "󰁹"];
          };
        };
      };
      style = ./style.css;
    };
  };
}
