# The desktop: COSMIC (System76), with its own login screen. GNOME was removed on 2026-12-04.
# The COSMIC module brings its apps (Files, Terminal, Edit, Settings, Store, ...), the keyring,
# file portals, NetworkManager, UPower and Bluetooth; this file adds the rest.
{ pkgs, ... }:

{
  services.desktopManager.cosmic.enable = true;
  services.displayManager.cosmic-greeter.enable = true;
  # unlock the login keyring (saved passwords) with the login password
  security.pam.services.cosmic-greeter.enableGnomeKeyring = true;

  # keyboard layout (COSMIC reads XKB's rules from here too)
  services.xserver.xkb = {
    layout = "us";
    variant = "";
  };

  # power modes in COSMIC's battery menu; drives the Lenovo platform profile (Fn+Q follows it)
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
