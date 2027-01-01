{...}: {
  imports = [
    ../../home/home.nix
  ];

  modules = {
    enable = true;

    ui.enable = true;
    daemons = {
      enable = true;
      sillytavern.enable = true;
      mpd.enable = false;
      mpd-discord-rpc.enable = false;
    };
    terminal = {
      enable = true;
      ncmpcpp.enable = false;
    };
    applications.enable = true;
  };
}
