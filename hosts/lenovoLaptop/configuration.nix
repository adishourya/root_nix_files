# lenovoLaptop: Legion Slim 5 16ARP9. What's particular to this machine and its user; the rest is
# in modules/ (one file per area, listed in modules/default.nix).
{ ... }:

{
  imports = [
    ./hardware-configuration.nix
    ../../modules
  ];

  networking.hostName = "lenovoLaptop";

  time.timeZone = "Europe/Amsterdam";
  i18n.defaultLocale = "en_US.UTF-8";
  i18n.extraLocaleSettings = {
    LC_ADDRESS = "nl_NL.UTF-8";
    LC_IDENTIFICATION = "nl_NL.UTF-8";
    LC_MEASUREMENT = "nl_NL.UTF-8";
    LC_MONETARY = "nl_NL.UTF-8";
    LC_NAME = "nl_NL.UTF-8";
    LC_NUMERIC = "nl_NL.UTF-8";
    LC_PAPER = "nl_NL.UTF-8";
    LC_TELEPHONE = "nl_NL.UTF-8";
    LC_TIME = "en_GB.UTF-8";
  };

  users.users.adi = {
    isNormalUser = true;
    description = "adi";
    # my services run from boot, and on after a logout: Rex's terminals (home/rex.nix)
    linger = true;
    # input: read access to the keyboards, for the bongo cats' key presses (bongobar)
    # (modules/hyprland.nix). It lets any program I run read raw key events, accepted 2026-12-05.
    extraGroups = [ "networkmanager" "wheel" "kvm" "input" ];
  };

  # First version installed; never change (see `man configuration.nix`).
  system.stateVersion = "26.11";
}
