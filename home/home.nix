{
  config,
  lib,
  host,
  ...
}: {
  # Basic home-manager setup
  home.username = host.username;
  home.homeDirectory = "/home/${host.username}";
  home.stateVersion = "26.11";

  # Enables the usage of home-manager CLI tool
  programs.home-manager.enable = true;

  nixpkgs.config.allowUnfree = true;

  home.file = {
    "Pictures/wallpapers/".source = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/.config/nixos/home/resources/wallpapers";
  };

  home.activation.linkLibrewolfChrome = lib.hm.dag.entryAfter ["writeBoundary"] ''
    lw_dir="$HOME/.config/librewolf/librewolf"
    profiles_ini="$lw_dir/profiles.ini"
    if [ -f "$profiles_ini" ]; then
      while IFS='=' read -r key val; do
        if [ "$key" = "Path" ] && [ -n "$val" ]; then
          case "$val" in
            /*) profile_dir="$val" ;;
            *)  profile_dir="$lw_dir/$val" ;;
          esac
          if [ -d "$profile_dir" ]; then
            run mkdir -p "$profile_dir/chrome"
            run ln -sfn "${./resources/browser/userChrome.css}" "$profile_dir/chrome/userChrome.css"
            run ln -sfn "${./resources/browser/userContent.css}" "$profile_dir/chrome/userContent.css"
          fi
        fi
      done < "$profiles_ini"
    fi
  '';

  imports = [
    ./modules
    ./scripts
  ];
}
