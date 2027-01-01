{...}: {
  imports = [
    ../../home/home.nix
  ];

  modules = {
    enable = true;

    ui = {
      enable = true;
      hyprland.powerSaving = true;
      hypridle.suspendOnIdle = true;
      waybar.powerSaving = true;
    };
    daemons = {
      enable = true;
      mpd.enable = false;
      mpd-discord-rpc.enable = false;
      sillytavern.enable = false;
    };
    terminal = {
      enable = true;
      llamacpp.enable = false;
    };
    applications = {
      enable = true;
      necessities.enable = true;
      fun.enable = false;
      tools.enable = true;
    };
  };
}
