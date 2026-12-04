# RTX 4070 Max-Q, BIOS set to Discrete only (no iGPU, no PRIME), by choice.
{ config, pkgs, ... }:

{
  hardware.graphics = {
    enable = true;
    enable32Bit = true;
    extraPackages = [ pkgs.nvidia-vaapi-driver ];
  };

  services.xserver.videoDrivers = [ "nvidia" ]; # needed on Wayland too

  hardware.nvidia = {
    open = true;
    modesetting.enable = true;
    # enables nvidia-suspend/-resume/-hibernate and PreserveVideoMemoryAllocations;
    # without these the laptop hung on wake on Arch (Flip event timeout)
    powerManagement.enable = true;
    nvidiaSettings = true;
    package = config.boot.kernelPackages.nvidiaPackages.stable;
  };

  # this machine only sleeps in s2idle
  boot.extraModprobeConfig = "options nvidia NVreg_EnableS0ixPowerManagement=1";

  environment.sessionVariables = {
    LIBVA_DRIVER_NAME = "nvidia";
    NVD_BACKEND = "direct";
  };
}
