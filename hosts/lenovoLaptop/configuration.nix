{ pkgs, ... }:

{
  imports = [
    ./hardware-configuration.nix
    ../../modules/nvidia.nix
    ../../modules/python.nix
    ../../modules/desktop.nix
    ../../modules/system.nix
    ../../modules/boot.nix
    ../../modules/scripts.nix
    ../../modules/prism.nix
  ];

  # boot loader: Limine, styled like Pond (modules/boot.nix)
  boot.loader.efi.canTouchEfiVariables = true;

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
    extraGroups = [ "networkmanager" "wheel" "kvm" ];
  };

  nixpkgs.config.allowUnfree = true;

  nix.settings = {
    experimental-features = [ "nix-command" "flakes" ];
    trusted-users = [ "root" "adi" ];
    auto-optimise-store = true;
  };
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 30d";
  };

  # First version installed; never change (see `man configuration.nix`).
  system.stateVersion = "26.11";
}
