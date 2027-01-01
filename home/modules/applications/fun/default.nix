{
  pkgs,
  lib,
  config,
  ...
}: let
  cfg = config.modules.applications.fun;
in {
  options.modules.applications.fun = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Enable the fun packages (Prism Launcher, Steam, etc...)";
    };
  };

  config = lib.mkIf cfg.enable {
    programs.prismlauncher.enable = true;

    home.packages = with pkgs; [
      steam-run # FHS container script to run standalone non-Nix binaries
      protontricks # Tool to manage Wine/Proton prefixes for Steam games
      mangohud # Performance and FPS overlay
      gamescope # SteamOS micro-compositor for windowing and scaling
      dotnet-runtime_10 # Nolvus Dashboard (.NET runtime)
      xorg.xrandr # Nolvus Dashboard resolution detection
      mesa-demos # glxinfo for Nolvus Dashboard GPU detection
    ];

    home.sessionVariables.DOTNET_ROOT = "${pkgs.dotnet-runtime_10}/share/dotnet";
  };
}
