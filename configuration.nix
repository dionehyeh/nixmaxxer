{
  imports = [
    ./hardware-configuration.nix
    ./modules/system/core.nix
    ./modules/system/networking.nix
    ./modules/system/shell.nix
    ./modules/desktop/mango-system.nix
    ./modules/desktop/sddm.nix
  ];

  system.stateVersion = "26.11";
}
