{
  config,
  lib,
  ...
}: let
  cfg = config.modules.ui.rofi;
  inherit (config.lib.formats.rasi) mkLiteral;
in {
  options.modules.ui.rofi = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Enable Walker";
    };
  };

  config = lib.mkIf cfg.enable {
    programs.rofi = {
      enable = true;

      settings = {
        cycle = true;
        modes = ["drun" "ssh" "window" "run"];
        terminal = "alacritty";
        show-icons = true;
        filebrowser-show-hidden = true;
        display-drun = "DRUN >";
        display-run = "EXEC >";
        display-dmenu = "MENU >";
        display-ssh = "SSH >";
        display-window = "NAV >";
      };
      theme = {
        "*" = {
          # Monochrome Palette
          bg = mkLiteral "#050505f0"; # Deep pitch black with slight opacity
          bg-alt = mkLiteral "#121212"; # Dark container background
          bg-selected = mkLiteral "#ffffff"; # Stark white highlight
          fg = mkLiteral "#ffffff"; # Crisp white text
          fg-alt = mkLiteral "#666666"; # Muted gray text
          fg-selected = mkLiteral "#000000"; # Black text on active selection
          border-clr = mkLiteral "#ffffff"; # Pure white borders

          # Resets
          background-color = mkLiteral "transparent";
          text-color = mkLiteral "@fg";
          margin = mkLiteral "0px";
          padding = mkLiteral "0px";
          spacing = mkLiteral "0px";
        };

        "window" = {
          background-color = mkLiteral "@bg";
          border = mkLiteral "1px solid";
          border-color = mkLiteral "@border-clr";
          border-radius = mkLiteral "0px";
          width = mkLiteral "550px";
          padding = mkLiteral "16px";
        };

        "mainbox" = {
          spacing = mkLiteral "14px";
        };

        "inputbar" = {
          background-color = mkLiteral "@bg-alt";
          border = mkLiteral "1px solid";
          border-color = mkLiteral "#333333";
          border-radius = mkLiteral "0px";
          padding = mkLiteral "10px 14px";
          spacing = mkLiteral "10px";
          children = mkLiteral "[ prompt, entry ]";
        };

        "prompt" = {
          text-color = mkLiteral "@fg";
        };

        "entry" = {
          placeholder = "Type to filter...";
          placeholder-color = mkLiteral "@fg-alt";
          text-color = mkLiteral "@fg";
        };

        "listview" = {
          lines = mkLiteral "7";
          columns = mkLiteral "1";
          fixed-height = mkLiteral "true";
          spacing = mkLiteral "4px";
          scrollbar = mkLiteral "false";
        };

        "element" = {
          padding = mkLiteral "8px 12px";
          border-radius = mkLiteral "0px";
          spacing = mkLiteral "10px";
          children = mkLiteral "[ element-text ]";
        };

        "element-text" = {
          vertical-align = mkLiteral "0.5";
          text-color = mkLiteral "inherit";
        };

        "element selected.normal" = {
          background-color = mkLiteral "@bg-selected";
          text-color = mkLiteral "@fg-selected";
        };
      };
    };
  };
}
