{
  config,
  lib,
  pkgs,
  host,
  ...
}: let
  cfg = config.sys.base;
  mkAtom = desc:
    lib.mkOption {
      type = lib.types.bool;
      default = cfg.enable;
      description = desc;
    };
in {
  options.sys.base = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = config.sys.enable;
      description = "Enable base system configuration.";
    };

    bootloader.enable = mkAtom "Enable systemd-boot EFI bootloader.";
    kernel.enable = mkAtom "Use latest Linux kernel packages.";
    nix.enable = mkAtom "Enable flakes, unfree packages, store optimisation, and weekly GC.";
    locale.enable = mkAtom "Configure UTC timezone, en_US locale, and console.";
    pki.enable = mkAtom "Trust custom PKI certificates (ProtonMail).";
    fstrim.enable = mkAtom "Enable weekly fstrim.";
    user.enable = mkAtom "Configure the user account, zsh, and base system packages.";
    ssh.enable = mkAtom "Remote configuration using SSH.";
    udisks2.enable = mkAtom "Auto-mounting of USB flash disks.";
    locate.enable = mkAtom "Periodic filename database for locate/plocate.";
  };

  config = lib.mkMerge [
    (lib.mkIf cfg.bootloader.enable {
      boot.loader = {
        efi.canTouchEfiVariables = true;
        systemd-boot.enable = true;
      };
    })

    (lib.mkIf cfg.kernel.enable {
      boot.kernelPackages = pkgs.linuxPackages_latest;
    })

    (lib.mkIf cfg.nix.enable {
      nixpkgs.config.allowUnfree = true;
      nix = {
        settings = {
          experimental-features = ["nix-command" "flakes"];
          auto-optimise-store = true;
        };
        gc = {
          automatic = true;
          dates = "weekly";
          options = "--delete-older-than 7d";
        };
        optimise.automatic = true;
      };
    })

    (lib.mkIf cfg.locale.enable {
      time.timeZone = "UTC";
      i18n.defaultLocale = "en_US.UTF-8";
      console = {
        font = "Lat2-Terminus16";
        keyMap = "us";
      };
    })

    (lib.mkIf cfg.pki.enable {
      # Placeholder self-signed certs for this sanitized copy — replace with
      # your own CA/proxy certificates.
      security.pki.certificateFiles = [
        ../../resources/protonmail/placeholder-cert.crt
        ../../resources/pki/placeholder-rootCA.crt
      ];
    })

    (lib.mkIf cfg.fstrim.enable {
      services.fstrim.enable = true;
    })

    (lib.mkIf cfg.user.enable {
      programs.zsh.enable = true;

      users.users.${host.username} = {
        isNormalUser = true;
        extraGroups = ["wheel" "networkmanager" "storage"];
        shell = pkgs.zsh;
        openssh.authorizedKeys.keys = lib.attrValues (import ../../resources/ssh-keys.nix);
      };

      environment.systemPackages = with pkgs; [
        vim
        curl
      ];

      environment.pathsToLink = ["/share/zsh"];
    })

    (lib.mkIf cfg.locate.enable {
      services.locate.enable = true;
    })

    (lib.mkIf cfg.udisks2.enable {
      services.udisks2 = {
        enable = true;
        settings = {
          "udisks.conf" = {
            udisks2 = {
              mount_point_template = "/home/${host.username}/flash/$LABEL";
            };
          };
        };
      };
    })
  ];
}
