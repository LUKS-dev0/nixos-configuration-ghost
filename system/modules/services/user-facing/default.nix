{
  config,
  lib,
  ...
}: {
  imports = [
    ./ai
    ./searxng
    ./navidrome
    ./vaultwarden
  ];

  options.sys.services."user-facing" = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Enable user-facing system services (AI, Navidrome, SearXNG, Vaultwarden).";
    };
  };
}
