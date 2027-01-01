{
  lib,
  config,
  host,
  ...
}: let
  cfg = config.modules.ui.hyprland;
  mkLua = lib.generators.mkLuaInline;
in {
  options.modules.ui.hyprland = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Enables Hyprland";
    };

    powerSaving = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Reduce GPU/battery usage (disable blur, shadows, infinite borderangle loop; enable VFR).";
    };
  };
  config = lib.mkIf cfg.enable {
    wayland.windowManager.hyprland = {
      enable = true;
      xwayland.enable = true;
      systemd.enable = true;

      settings = {
        monitor =
          map (m: {
            output = m.name;
            mode = m.mode;
            position = m.position;
            scale = m.scale;
          })
          host.monitors;

        config = {
          general = {
            gaps_in = 5;
            gaps_out = 8;
            border_size = 2;
            col = {
              active_border = {
                colors = [
                  "rgba(ffffffee)"
                  "rgba(ffffff44)"
                ];
                angle = 45;
              };
              inactive_border = "rgba(3f384399)";
            };
            layout = "dwindle";
          };

          input = {
            kb_layout = "us,cz";
            kb_options = "grp:alt_shift_toggle";
          };

          decoration = {
            rounding = 0;
            blur = {
              enabled = !cfg.powerSaving;
              size = 6;
              passes = 1;
              new_optimizations = true;
            };
            shadow = {
              enabled = !cfg.powerSaving;
              color = "rgba(ffffff1f)";
              color_inactive = "rgba(ffffff02)";
              range = 2;
            };
            dim_inactive = true;
            dim_strength = 0.2;
            active_opacity = 1;
            inactive_opacity = 1;
          };

          animations = {
            # Animations keep the GPU awake; disable them on battery-saving hosts.
            enabled = !cfg.powerSaving;
          };
        };

        # Design System Bezier Tokens
        curve = [
          {
            _args = [
              "digital"
              {
                type = "bezier";
                points = [[0.1 0.9] [0.1 1.0]];
              }
            ];
          } # Sharp, aggressive snap for digital rendering
          {
            _args = [
              "crt"
              {
                type = "bezier";
                points = [[0.0 0.6] [0.4 1.0]];
              }
            ];
          } # Quick ramp-up, long tail for phosphor fades
          {
            _args = [
              "linear"
              {
                type = "bezier";
                points = [[0.0 0.0] [1.0 1.0]];
              }
            ];
          } # Mathematical linearity for infinite loops
        ];

        # Strict adherence: NO sliding. Only fades and high-percentage popins.
        animation = [
          # --- Windows (Digital Buffer Rendering) ---
          {
            leaf = "windowsIn";
            enabled = true;
            speed = 2;
            bezier = "digital";
            style = "popin 95%";
          } # Barely scales—just snaps into existence
          {
            leaf = "windowsOut";
            enabled = true;
            speed = 1.5;
            bezier = "digital";
            style = "popin 95%";
          } # Rapid collapse
          {
            leaf = "windowsMove";
            enabled = true;
            speed = 2;
            bezier = "digital";
          } # Instantaneous, robotic repositioning

          # --- Layers & UI (wofi, waybar) ---
          {
            leaf = "layersIn";
            enabled = true;
            speed = 1.5;
            bezier = "crt";
            style = "fade";
          } # Fast CRT monitor illumination
          {
            leaf = "layersOut";
            enabled = true;
            speed = 1;
            bezier = "crt";
            style = "fade";
          } # Power-off decay

          # --- Fades (Transparency, Shadows, Glows) ---
          {
            leaf = "fadeIn";
            enabled = true;
            speed = 1.5;
            bezier = "crt";
          }
          {
            leaf = "fadeOut";
            enabled = true;
            speed = 1;
            bezier = "crt";
          }
          {
            leaf = "fadeSwitch";
            enabled = true;
            speed = 1;
            bezier = "digital";
          } # Instant opacity swap on focus change
          {
            leaf = "fadeDim";
            enabled = true;
            speed = 2;
            bezier = "crt";
          } # Smooth background dimming
          {
            leaf = "fadeShadow";
            enabled = true;
            speed = 2;
            bezier = "crt";
          }

          # --- The Cyberpunk Core ---
          {
            leaf = "border";
            enabled = true;
            speed = 1;
            bezier = "digital";
          } # Instant color switch when focus changes
          {
            leaf = "borderangle";
            enabled = !cfg.powerSaving;
            speed = 30;
            bezier = "linear";
            style = "loop";
          } # Infinite synthwave gradient rotation (disabled in powerSaving to allow GPU idle)

          # --- Workspaces (Strictly Fade) ---
          {
            leaf = "workspaces";
            enabled = true;
            speed = 1.5;
            bezier = "crt";
            style = "fade";
          } # Flash to next workspace, no dragging
          {
            leaf = "specialWorkspace";
            enabled = true;
            speed = 1.5;
            bezier = "crt";
            style = "fade";
          } # Scratchpad appears like a ghosted terminal
        ];

        # Autostart
        on = [
          {
            _args = [
              "hyprland.start"
              (mkLua ''
                function()
                  hl.exec_cmd("wl-paste --type text --watch cliphist store")
                  hl.exec_cmd("wl-paste --type image --watch cliphist store")
                  hl.exec_cmd("waybar")
                  ${lib.optionalString (!cfg.powerSaving) ''
                  hl.exec_cmd("activate-linux -t 'Activate NixOS' -m 'Go to settings to activate NixOS' -c 1-1-1-0.4 -s 1.05")
                  hl.exec_cmd("librewolf", {workspace = "2 silent"})
                  hl.exec_cmd("discord", {workspace = "3 silent"})
                  hl.exec_cmd("feishin", {workspace = "4 silent"})
                  hl.exec_cmd("alacritty --title aerc -e aerc", {workspace = "5 silent"})
                  hl.exec_cmd("easyeffects", {workspace = "10 silent"})
                  hl.exec_cmd("pavucontrol", {workspace = "10 silent"})
                ''}
                  hl.exec_cmd("hyprctl dispatch 'hl.dsp.focus({ workspace = 1 })'")
                end
              '')
            ];
          }
        ];

        window_rule = [
          {
            name = "discord-workspace";
            match = {class = "discord";};
            workspace = "3 silent";
          }
          {
            name = "feishin-workspace";
            match = {class = "feishin";};
            workspace = "4 silent";
          }
          {
            name = "aerc-workspace";
            match = {
              class = "Alacritty";
              title = "aerc";
            };
            workspace = "5 silent";
          }
          {
            name = "easyeffects-workspace";
            match = {class = "com.github.wwmm.easyeffects";};
            workspace = "10 silent";
          }
          {
            name = "pavucontrol-workspace";
            match = {class = "pavucontrol";};
            workspace = "10 silent";
          }
        ];

        workspace_rule = [
          {
            workspace = "1";
            monitor = "DP-2";
          }
          {
            workspace = "2";
            monitor = "HDMI-A-1";
          }
          {
            workspace = "3";
            monitor = "HDMI-A-1";
          }
          {
            workspace = "4";
            monitor = "HDMI-A-1";
          }
          {
            workspace = "10";
            monitor = "HDMI-A-1";
          }
        ];

        bind = [
          # General Keybinds
          {_args = ["SUPER + T" (mkLua "hl.dsp.exec_cmd('alacritty')")];}
          {_args = ["SUPER + C" (mkLua "hl.dsp.window.close()")];}
          {_args = ["SUPER + SPACE" (mkLua "hl.dsp.exec_cmd('rofi -show drun')")];}
          {_args = ["SUPER + V" (mkLua "hl.dsp.exec_cmd(\"cliphist list | rofi -dmenu -p 'CLIP >' | cliphist decode | wl-copy\")")];}
          {_args = ["SUPER + S" (mkLua "hl.dsp.exec_cmd('rofi -show ssh')")];}
          {_args = ["SUPER + E" (mkLua "hl.dsp.exec_cmd('rofi-filebrowser')")];}
          {_args = ["SUPER + R" (mkLua "hl.dsp.exec_cmd('rofi-wdbrowser')")];}
          {_args = ["SUPER + B" (mkLua "hl.dsp.exec_cmd('librewolf')")];}
          {_args = ["SUPER + M" (mkLua "hl.dsp.exit()")];}
          {_args = ["SUPER + P" (mkLua "hl.dsp.exec_cmd('screenshot-slurp')")];}
          {_args = ["SUPER + SHIFT + L" (mkLua "hl.dsp.exec_cmd('hyprlock')")];}

          # Music Control
          {_args = ["XF86AudioLowerVolume" (mkLua "hl.dsp.exec_cmd('playerctl volume 0.05-')")];}
          {_args = ["XF86AudioRaiseVolume" (mkLua "hl.dsp.exec_cmd('playerctl volume 0.05+')")];}
          {_args = ["XF86AudioMute" (mkLua "hl.dsp.exec_cmd('playerctl volume 0')")];}
          {_args = ["XF86AudioPrev" (mkLua "hl.dsp.exec_cmd('playerctl previous')")];}
          {_args = ["XF86AudioPlay" (mkLua "hl.dsp.exec_cmd('playerctl play-pause')")];}
          {_args = ["XF86AudioNext" (mkLua "hl.dsp.exec_cmd('playerctl next')")];}

          # Brightness control
          {_args = ["XF86MonBrightnessDown" (mkLua "hl.dsp.exec_cmd('brightnessctl -s set 10%-')")];}
          {_args = ["XF86MonBrightnessUp" (mkLua "hl.dsp.exec_cmd('brightnessctl -s set 10%+')")];}

          # Power off/Reboot
          # route through `pwr` so the clipboard (selections + cliphist) is wiped first
          {_args = ["SUPER + ESCAPE" (mkLua "hl.dsp.exec_cmd('pwr off')")];}
          {_args = ["SUPER + SHIFT + ESCAPE" (mkLua "hl.dsp.exec_cmd('pwr reboot')")];}

          # Window State Toggles
          {_args = ["SUPER + F" (mkLua "hl.dsp.window.float({action = 'toggle'})")];}
          {_args = ["SUPER + SHIFT + F" (mkLua "hl.dsp.window.fullscreen({action = 'toggle'})")];}

          # Moving focus (WASD + up,down,left,right)
          {_args = ["SUPER + H" (mkLua "hl.dsp.focus({direction = 'left'})")];}
          {_args = ["SUPER + L" (mkLua "hl.dsp.focus({direction = 'right'})")];}
          {_args = ["SUPER + K" (mkLua "hl.dsp.focus({direction = 'up'})")];}
          {_args = ["SUPER + J" (mkLua "hl.dsp.focus({direction = 'down'})")];}

          {_args = ["SUPER + left" (mkLua "hl.dsp.focus({direction = 'left'})")];}
          {_args = ["SUPER + right" (mkLua "hl.dsp.focus({direction = 'right'})")];}
          {_args = ["SUPER + up" (mkLua "hl.dsp.focus({direction = 'up'})")];}
          {_args = ["SUPER + down" (mkLua "hl.dsp.focus({direction = 'down'})")];}

          # Workspace switching
          {_args = ["SUPER + 1" (mkLua "hl.dsp.focus({workspace = 1})")];}
          {_args = ["SUPER + 2" (mkLua "hl.dsp.focus({workspace = 2})")];}
          {_args = ["SUPER + 3" (mkLua "hl.dsp.focus({workspace = 3})")];}
          {_args = ["SUPER + 4" (mkLua "hl.dsp.focus({workspace = 4})")];}
          {_args = ["SUPER + 5" (mkLua "hl.dsp.focus({workspace = 5})")];}
          {_args = ["SUPER + 6" (mkLua "hl.dsp.focus({workspace = 6})")];}
          {_args = ["SUPER + 7" (mkLua "hl.dsp.focus({workspace = 7})")];}
          {_args = ["SUPER + 8" (mkLua "hl.dsp.focus({workspace = 8})")];}
          {_args = ["SUPER + 9" (mkLua "hl.dsp.focus({workspace = 9})")];}
          {_args = ["SUPER + 0" (mkLua "hl.dsp.focus({workspace = 10})")];}

          # Moving programs between workspaces
          {_args = ["SUPER + SHIFT + 1" (mkLua "hl.dsp.window.move({workspace = 1})")];}
          {_args = ["SUPER + SHIFT + 2" (mkLua "hl.dsp.window.move({workspace = 2})")];}
          {_args = ["SUPER + SHIFT + 3" (mkLua "hl.dsp.window.move({workspace = 3})")];}
          {_args = ["SUPER + SHIFT + 4" (mkLua "hl.dsp.window.move({workspace = 4})")];}
          {_args = ["SUPER + SHIFT + 5" (mkLua "hl.dsp.window.move({workspace = 5})")];}
          {_args = ["SUPER + SHIFT + 6" (mkLua "hl.dsp.window.move({workspace = 6})")];}
          {_args = ["SUPER + SHIFT + 7" (mkLua "hl.dsp.window.move({workspace = 7})")];}
          {_args = ["SUPER + SHIFT + 8" (mkLua "hl.dsp.window.move({workspace = 8})")];}
          {_args = ["SUPER + SHIFT + 9" (mkLua "hl.dsp.window.move({workspace = 9})")];}
          {_args = ["SUPER + SHIFT + 0" (mkLua "hl.dsp.window.move({workspace = 10})")];}

          # Resizing/Moving windows (mouse)
          {_args = ["SUPER + mouse:272" (mkLua "hl.dsp.window.drag()") {mouse = true;}];}
          {_args = ["SUPER + mouse:273" (mkLua "hl.dsp.window.resize()") {mouse = true;}];}
        ];
      };
    };
  };
}
