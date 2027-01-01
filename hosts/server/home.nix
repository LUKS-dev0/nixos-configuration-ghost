{...}: {
  imports = [
    ../../home/home.nix
  ];

  modules = {
    enable = true;

    ui.enable = false;
    daemons = {
      enable = true;
      mpd.enable = false;
      mpd-discord-rpc.enable = false;
      sillytavern.enable = false;
    };
    terminal= { enable = true; ncmpcpp.enable = false; aerc.enable = false; programming.enable =false; llamacpp.enable = false;};
    terminal.beets.library = "/srv/music";
    applications.enable = false;
  };
}
