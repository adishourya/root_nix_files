# The desktop: COSMIC (System76), plus audio, Bluetooth, power profiles, printing, flatpak and
# fonts. The COSMIC module brings its apps (Files, Terminal, Edit, Settings, Store, ...), the
# keyring, file portals, NetworkManager, UPower and Bluetooth; this file adds the rest. The
# login screen is in gdm.nix. GNOME was removed on 2026-12-04.
{ pkgs, inputs, ... }:

let
  # my panel applets (~/code/cosmic-applets-rune): workspace dots in place of COSMIC's numbers
  runeApplets = pkgs.callPackage "${inputs.cosmic-applets-rune}/package.nix" { };
in
{
  services.desktopManager.cosmic.enable = true;
  # system-wide, where cosmic-panel finds applets' .desktop files; placed in the panel by
  # home/dotfiles/cosmic/com.system76.CosmicPanel.Panel/v1/plugins_wings
  environment.systemPackages = [ runeApplets ];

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
