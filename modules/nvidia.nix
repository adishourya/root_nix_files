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
    # PreserveVideoMemoryAllocations, plus (with the next line) nvidia-suspend/-resume/
    # -hibernate, which save the GPU's memory to disk around sleep; without them the laptop
    # hung on wake on Arch (Flip event timeout)
    powerManagement.enable = true;
    # With the open driver >= 595, NixOS defaults to the driver's kernel suspend notifiers
    # instead of those services. That is what was running when the first sleep on NixOS never
    # woke up (2026-12-05: journal ends at "PM: suspend entry (s2idle)"); back to the services
    # that worked on Arch.
    powerManagement.kernelSuspendNotifier = false;
    nvidiaSettings = true;
    package = config.boot.kernelPackages.nvidiaPackages.stable;
  };

  # this machine only sleeps in s2idle; the GPU's memory is saved to /var/tmp (on disk, room
  # for its 8 GB) rather than the driver's default /tmp.
  # UseKernelSuspendNotifiers=0: the 620 driver turns its kernel notifiers on by itself (the
  # option above only stops NixOS adding it), and then has no /proc/driver/nvidia/suspend, so
  # nvidia-sleep.sh exits at once and the services do nothing: the second sleep (2026-12-05)
  # hung the same way, nvidia-suspend done in 30 ms.
  boot.extraModprobeConfig = ''
    options nvidia NVreg_EnableS0ixPowerManagement=1 NVreg_TemporaryFilePath=/var/tmp NVreg_UseKernelSuspendNotifiers=0
  '';

  environment.sessionVariables = {
    LIBVA_DRIVER_NAME = "nvidia";
    NVD_BACKEND = "direct";
  };
}
