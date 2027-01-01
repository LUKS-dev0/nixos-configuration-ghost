{
  lib,
  config,
  pkgs,
  ...
}: let
  cfg = config.modules.ui.icons-fonts;
in {
  options.modules.ui.icons-fonts.enable = lib.mkEnableOption "fonts and icon assets" // {default = true;};

  config = lib.mkIf cfg.enable {
    fonts.fontconfig.enable = true;

    home.packages = with pkgs; [
      nerd-fonts.jetbrains-mono
      kode-mono
    ];

    home.file.".local/share/fonts/iconLibrewolf.ttf".source = ../../../resources/fonts/LibrewolfLogo.ttf;
    home.file.".local/share/fonts/Exo2-VariableFont_wght.tff".source = ../../../resources/fonts/Exo2/Exo2-VariableFont_wght.ttf;
    home.file.".local/share/fonts/Exo2-Italic-VariableFont_wght.tff".source = ../../../resources/fonts/Exo2/Exo2-Italic-VariableFont_wght.ttf;

    fonts.fontconfig.defaultFonts = {
      monospace = [
        "LibrewolfLogo"
        "Kode Mono"
      ];
      sansSerif = [
        "LibrewolfLogo"
        "Exo 2"
        "JetBrains Nerd Font"
      ];
    };
  };
}
