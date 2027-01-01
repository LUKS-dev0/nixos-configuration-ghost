# ~/.config/home-manager/modules/terminal
{
  config,
  lib,
  ...
}: let
  cfg = config.modules.terminal;
in {
  imports = [
    ./alacritty
    ./zsh
    ./git
    ./ncmpcpp
    ./nixvim
    ./ssh
    ./pi-coding-agent
    ./simple
    ./aerc
    ./eza
    ./starship
    ./programming
    ./tmux
    ./llamacpp
    ./beets
  ];

  options.modules.terminal = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = config.modules.enable;
      description = "Toggle for all Terminal-related programs";
    };
  };

  config.modules.terminal = lib.genAttrs [
    "alacritty"
    "zsh"
    "git"
    "ncmpcpp"
    "nixvim"
    "ssh"
    "pi"
    "simple"
    "aerc"
    "eza"
    "starship"
    "programming"
    "tmux"
    "llamacpp"
    "beets"
  ] (_: {enable = lib.mkDefault cfg.enable;});
}
