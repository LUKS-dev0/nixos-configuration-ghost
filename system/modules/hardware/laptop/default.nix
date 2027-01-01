{
  config,
  lib,
  ...
}: let
  cfg = config.sys.hardware.laptop;
  mkAtom = desc:
    lib.mkOption {
      type = lib.types.bool;
      default = cfg.enable;
      description = desc;
    };
in {
  options.sys.hardware.laptop = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Enable laptop power-efficiency and thermal optimizations.";
    };

    tlp.enable = mkAtom "Enable TLP aggressive battery power management.";
    powertop.enable = mkAtom "Enable powertop auto-tuning on boot.";
    thermald.enable = mkAtom "Enable Intel thermald daemon.";
    upower.enable = mkAtom "Enable UPower battery monitoring service.";
  };

  config = lib.mkMerge [
    (lib.mkIf cfg.tlp.enable {
      services.power-profiles-daemon.enable = false;
      services.tlp = {
        enable = true;
        settings = {
          # TLP 1.9+ profiles: PRF = plugged-in performance,
          # BAL = balanced, SAV = on-battery maximum savings.
          CPU_SCALING_GOVERNOR_ON_PRF = "performance";
          CPU_SCALING_GOVERNOR_ON_BAL = "schedutil";
          CPU_SCALING_GOVERNOR_ON_SAV = "powersave";

          CPU_ENERGY_PERF_POLICY_ON_PRF = "performance";
          CPU_ENERGY_PERF_POLICY_ON_BAL = "balance_power";
          CPU_ENERGY_PERF_POLICY_ON_SAV = "power";

          CPU_BOOST_ON_PRF = 1;
          CPU_BOOST_ON_BAL = 1;
          CPU_BOOST_ON_SAV = 0;

          # Cap battery CPU at 2.5 GHz to avoid turbo spikes draining the battery.
          CPU_MAX_FREQ_ON_SAV = 2500000;

          PLATFORM_PROFILE_ON_PRF = "performance";
          PLATFORM_PROFILE_ON_BAL = "balanced";
          PLATFORM_PROFILE_ON_SAV = "low-power";

          PCIE_ASPM_ON_PRF = "default";
          PCIE_ASPM_ON_BAL = "default";
          PCIE_ASPM_ON_SAV = "powersupersave";

          RUNTIME_PM_ON_PRF = "on";
          RUNTIME_PM_ON_BAL = "on";
          RUNTIME_PM_ON_SAV = "auto";

          SATA_LINKPWR_ON_PRF = "max_performance";
          SATA_LINKPWR_ON_BAL = "high";
          SATA_LINKPWR_ON_SAV = "med_power_with_dipm";

          USB_AUTOSUSPEND = 1;

          SOUND_POWER_SAVE_ON_PRF = 1;
          SOUND_POWER_SAVE_ON_BAL = 1;
          SOUND_POWER_SAVE_ON_SAV = 1;

          WIFI_PWR_ON_PRF = "off";
          WIFI_PWR_ON_BAL = "on";
          WIFI_PWR_ON_SAV = "on";

          DISABLE_WAKE_ON_LAN = 1;

          # Battery longevity: charge only 60-80% (both batteries, if present).
          # Stays in the mid-range and avoids shallow full-charge cycles.
          START_CHARGE_THRESH_BAT0 = 60;
          STOP_CHARGE_THRESH_BAT0 = 80;
          START_CHARGE_THRESH_BAT1 = 60;
          STOP_CHARGE_THRESH_BAT1 = 80;
          RESTORE_THRESHOLDS_ON_BAT = 1;
        };
      };
    })

    (lib.mkIf cfg.enable {
      services.logind.settings.Login = {
        HandleLidSwitch = "suspend";
        HandleLidSwitchDocked = "suspend";
        HandlePowerBtn = "suspend";
        IdleAction = "suspend";
        IdleActionSec = 300;
      };
    })

    (lib.mkIf cfg.powertop.enable {
      powerManagement.powertop.enable = true;
    })

    (lib.mkIf cfg.thermald.enable {
      services.thermald.enable = true;
    })

    (lib.mkIf cfg.upower.enable {
      services.upower.enable = true;
    })
  ];
}
