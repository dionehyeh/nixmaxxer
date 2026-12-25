{
  # Conflicts with TLP
  services.power-profiles-daemon.enable = false;

  # Enables amd-pstate-epp on Zen 3 Cezanne (falls back cleanly if CPPC isn't exposed in BIOS)
  boot.kernelParams = [ "amd_pstate=active" ];

  services.tlp = {
    enable = true;
    settings = {
      # CPU governor & Energy Performance Preference (amd-pstate-epp)
      CPU_SCALING_GOVERNOR_ON_AC = "performance";
      CPU_SCALING_GOVERNOR_ON_BAT = "powersave";
      CPU_ENERGY_PERF_POLICY_ON_AC = "performance";
      CPU_ENERGY_PERF_POLICY_ON_BAT = "power"; # switch to "balance_power" if UI feels sluggish

      # Disable turbo boost on battery for cooler temps & noticeably longer runtime
      CPU_BOOST_ON_AC = 1;
      CPU_BOOST_ON_BAT = 0;

      # Lenovo ideapad_acpi firmware platform profile (fan/power curve)
      PLATFORM_PROFILE_ON_AC = "performance";
      PLATFORM_PROFILE_ON_BAT = "low-power";

      # Device & bus power management
      RUNTIME_PM_ON_AC = "on";
      RUNTIME_PM_ON_BAT = "auto";
      PCIE_ASPM_ON_AC = "default";
      PCIE_ASPM_ON_BAT = "powersupersave";
      WIFI_PWR_ON_AC = "off";
      WIFI_PWR_ON_BAT = "on";
      USB_AUTOSUSPEND = 1;

      # Optional: Lenovo battery conservation mode (~55-60% cap to protect battery on AC).
      # Uses boolean 0/1 on IdeaPad laptops (0 = start dummy, 1 = enable cap).
      # Leave commented out when you need a full 100% charge away from a charger.
      # START_CHARGE_THRESH_BAT0 = 0;
      # STOP_CHARGE_THRESH_BAT0 = 1;
    };
  };
}
