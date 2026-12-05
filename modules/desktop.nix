# The desktop around the Hyprland session (hyprland.nix): audio, Bluetooth, battery and power
# profiles, printing, the keyring, file portals, Firefox, flatpak and fonts. The login screen is
# in gdm.nix. COSMIC brought some of these itself until it was removed (2026-12-05).
{ pkgs, ... }:

{
  # power modes (Caelestia's battery menu); drives the Lenovo platform profile (Fn+Q
  # follows it)
  services.power-profiles-daemon.enable = true;
  services.upower.enable = true;

  services.printing.enable = true;

  # saved passwords (Secret Service): unlocked at login by GDM (gdm.nix)
  services.gnome.gnome-keyring.enable = true;
  # file open/save dialogs and the like: Hyprland's portal (hyprland.nix) has none of its own
  xdg.portal.extraPortals = [ pkgs.xdg-desktop-portal-gtk ];
  # Files (cosmic-files): mounting USB drives, the trash, network locations
  services.udisks2.enable = true;
  services.gvfs.enable = true;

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
