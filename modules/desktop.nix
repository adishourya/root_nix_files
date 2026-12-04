{ pkgs, ... }:

{
  services.displayManager.gdm.enable = true;
  services.desktopManager.gnome.enable = true;

  services.xserver.xkb = {
    layout = "us";
    variant = "";
  };

  # GNOME's power mode menu; drives the Lenovo platform profile (Fn+Q follows it)
  services.power-profiles-daemon.enable = true;
  services.upower.enable = true;

  services.printing.enable = true;

  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };
  hardware.enableRedistributableFirmware = true; # includes sof-firmware

  hardware.bluetooth.enable = true;

  programs.firefox.enable = true;

  services.flatpak.enable = true;

  fonts.packages = with pkgs; [
    inter
    martian-mono
    noto-fonts
    noto-fonts-color-emoji
    material-symbols
  ];
}
