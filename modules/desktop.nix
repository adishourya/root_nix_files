# What every session uses (Hyprland and COSMIC alike): audio, Bluetooth, battery and power
# profiles, printing, Firefox, flatpak and fonts. The sessions themselves are in hyprland.nix and
# cosmic.nix, the login screen in gdm.nix.
{ pkgs, ... }:

{
  # power modes (COSMIC's battery menu, Caelestia); drives the Lenovo platform profile (Fn+Q
  # follows it)
  services.power-profiles-daemon.enable = true;
  services.upower.enable = true;

  services.printing.enable = true;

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
