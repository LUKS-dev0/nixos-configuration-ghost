{ lib, config, ... }:
let
  cfg = config.modules.daemons.mpd-discord-rpc;
in
{
  options.modules.daemons.mpd-discord-rpc = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Enable MPD-Discord-RPC"; 
    };
  };

  config = lib.mkIf cfg.enable {
  services.mpd-discord-rpc = {
    enable = true;
   
    # Optional settings (defaults to localhost:6600)
    settings = {
      hosts = [ "127.0.0.1:6600" ];
      
      # Optional formatting options for Discord Rich Presence
      format = {
        # 1. Shows when the profile card is open (top line)
        details = "$title";

        # 2. Shows on the second line of the profile card, AND 
        #    serves as the unclicked status text because display_type = "state"
        state = "$artist | $album";

        # Options: "state", "details", or "name"
        display_type = "state";  

      timestamp = "elapsed";
      };
    };
  };
  };
}
