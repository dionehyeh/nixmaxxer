{
  imports = [
    
    ./hardware-configuration.nix
    ./modules/system/core.nix
    ./modules/system/networking.nix
    ./modules/system/shell.nix
    ./modules/system/audio.nix
    ./modules/system/graphics.nix
    ./modules/system/power.nix
    ./modules/system/performance.nix
    ./modules/system/hardware.nix
    ./modules/system/gaming.nix
    ./modules/desktop/mango-system.nix
    ./modules/desktop/sddm.nix
  ];

  system.stateVersion = "26.11";
}
