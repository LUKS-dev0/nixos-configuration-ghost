{
  config,
  lib,
  pkgs,
  host,
  ...
}: let
  cfg = config.sys.services.virtualization;
in {
  options.sys.services.virtualization = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Enable KVM/libvirtd and virt-manager.";
    };
  };

  config = lib.mkIf (cfg.enable && config.sys.services.enable) {
    # Enable KVM / libvirtd daemon
    virtualisation.libvirtd = {
      enable = true;
      qemu = {
        package = pkgs.qemu_kvm;
        runAsRoot = true;
        swtpm.enable = true; # Recommended for folder sharing between guest and host
        vhostUserPackages = [pkgs.virtiofsd];
      };
    };

    # Enable virt-manager GUI
    programs.virt-manager.enable = true;

    # Add your user to the libvirtd group to grant VM management permissions
    users.users.${host.username}.extraGroups = ["libvirtd"];
  };
}
