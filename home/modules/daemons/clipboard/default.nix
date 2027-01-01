# ~/.config/home-manager/modules/daemons/cliphist
{ pkgs, lib, config, ...}:
let
  cfg = config.modules.daemons.cliphist;
in
{
  options.modules.daemons.cliphist = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Enable cliboard history";
    };
  };

  config = lib.mkIf cfg.enable {
  services.cliphist ={
    enable = true;
    allowImages = true;
    systemdTargets = "hyprland-session.target"; # Tells cliphist to run when Hyprland starts 
 
    extraOptions = [
      # Cap maximum history items stored (Default: 0 / unlimited)
      "-max-items" "unlimited"

      # Avoid duplicate search clutter when searching old items
      "-max-dedupe-search" "10"
    ];
  };

  # Could be in ~/.config/home-manager/terminal/wl-clipboard
  home.packages = with pkgs; [
      wl-clipboard
    ];
  };
}
