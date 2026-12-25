{ lib, ... }:

{
  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };

  services.xserver.videoDrivers = [ "amdgpu" "nvidia" ];

  hardware.nvidia = {
    modesetting.enable = true;
    open = true; # recommended for RTX 2050 (Ampere GA107)

    powerManagement = {
      enable = true;
      finegrained = true; # RTD3: drops RTX 2050 into D3cold when idle
    };

    # Dynamically shifts power budget between CPU and dGPU on AC
    dynamicBoost.enable = true;

    prime = {
      offload = {
        enable = true;
        enableOffloadCmd = true; # provides `nvidia-offload`
      };

      amdgpuBusId = "PCI:5@0:0:0";
      nvidiaBusId = "PCI:1@0:0:0";
    };
  };

  # Store VRAM suspend dump on disk instead of /tmp (safer with 8GB RAM)
  boot.kernelParams = [
    "nvidia.NVreg_TemporaryFilePath=/var/tmp"
  ];

  # Extra systemd-boot entry for when you switch BIOS to UMA Graphics
  # (skips NVIDIA modules/daemons completely for zero wasted RAM & cleaner logs)
  specialisation.uma-battery.configuration = {
    system.nixos.tags = [ "uma-battery" ];
    services.xserver.videoDrivers = lib.mkForce [ "amdgpu" ];
    hardware.nvidia.dynamicBoost.enable = lib.mkForce false;
    hardware.nvidia.powerManagement.enable = lib.mkForce false;
    hardware.nvidia.powerManagement.finegrained = lib.mkForce false;
    hardware.nvidia.prime.offload.enable = lib.mkForce false;
    hardware.nvidia.prime.offload.enableOffloadCmd = lib.mkForce false;
  };
}
