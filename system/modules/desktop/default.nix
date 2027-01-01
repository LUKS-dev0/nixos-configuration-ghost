{
  config,
  lib,
  pkgs,
  host,
  ...
}: let
  cfg = config.sys.desktop;
  mkAtom = desc:
    lib.mkOption {
      type = lib.types.bool;
      default = cfg.enable;
      description = desc;
    };
in {
  imports = [
    ./flatpak
  ];

  options.sys.desktop = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = config.sys.enable;
      description = "Enable desktop environment system services.";
    };

    hyprland.enable = mkAtom "Enable Hyprland and XWayland.";
    audio.enable = mkAtom "Enable PipeWire audio with PulseAudio compatibility.";
    printing.enable = mkAtom "Enable CUPS printing.";
    nixLd.enable = mkAtom "Enable nix-ld for dynamically linked Linux binaries.";
  };

  config = lib.mkMerge [
    (lib.mkIf cfg.hyprland.enable {
      programs.hyprland = {
        enable = true;
        xwayland.enable = true;
      };
      security.pam.services.hyprlock = {};
    })

    (lib.mkIf cfg.audio.enable {
      services.pipewire = {
        enable = true;
        pulse.enable = true;
      };
    })

    (lib.mkIf cfg.printing.enable {
      services.printing.enable = true;
    })

    (lib.mkIf cfg.nixLd.enable {
      programs.nix-ld = {
        enable = true;
        libraries = with pkgs; [
          # X11 display
          libX11
          libXcursor
          libXext
          libXfixes
          libXi
          libXinerama
          libXrandr
          libXrender
          libICE
          libSM
          libxcb
          libxkbcommon
          # Graphics
          libGL
          libglvnd
          libgbm
          vulkan-loader
          wayland
          # Wine / Proton (Steam, Fluorine)
          nss
          nspr
          expat
          stdenv.cc.cc.lib
          lz4 # BSArch (Nolvus BSA unpacker)
          # CEF / Chromium (Nolvus Dashboard browser)
          glib
          atk
          at-spi2-atk
          at-spi2-core
          cairo
          pango
          (lib.getLib cups)
          libdrm
          libXcomposite
          libXdamage
          # Audio
          libpulseaudio
          alsa-lib
          # Misc runtime
          fontconfig
          dbus
        ];
      };
    })
  ];
}
