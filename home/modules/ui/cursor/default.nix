{
  lib,
  config,
  pkgs,
  ...
}: let
  cfg = config.modules.ui.cursor;
  mkLua = lib.generators.mkLuaInline;
in {
  options.modules.ui.cursor.enable = lib.mkEnableOption "cursor theme and GTK cursor config" // {default = true;};

  config = lib.mkIf cfg.enable {
    home.packages = [
      pkgs.bibata-cursors
    ];

    # Global GTK enable, required for pointerCursor
    gtk.enable = true;

    # Manages GTK, X11, and cursor environment defaults
    home.pointerCursor = {
      enable = true;
      gtk.enable = true;
      x11.enable = true;
      package = pkgs.bibata-cursors;
      name = "Bibata-Modern-Classic";
      size = 20;
    };

    # Ensures variables are set for Wayland sessions
    home.sessionVariables = {
      XCURSOR_THEME = "Bibata-Modern-Classic";
      XCURSOR_SIZE = "20";
      HYPRCURSOR_THEME = "Bibata-Modern-Classic";
      HYPRCURSOR_SIZE = "20";
    };

    wayland.windowManager.hyprland.settings = {
      env = [
        {_args = ["XCURSOR_THEME" "Bibata-Modern-Classic"];}
        {_args = ["XCURSOR_SIZE" "20"];}
        {_args = ["HYPRCURSOR_THEME" "Bibata-Modern-Classic"];}
        {_args = ["HYPRCURSOR_SIZE" "20"];}
      ];

      on = [
        {
          _args = [
            "hyprland.start"
            (mkLua "function() hl.exec_cmd('hyprctl setcursor Bibata-Modern-Classic 20') end")
          ];
        }
      ];
    };
  };
}
