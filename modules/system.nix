{ pkgs, ... }:

{
  programs.zsh = {
    enable = true;
    enableGlobalCompInit = false; # ~/.zshrc runs compinit itself (once, cached)
    promptInit = "";              # ~/.zshrc sets its own prompt
  };
  users.defaultUserShell = pkgs.zsh;
  # completions of packages installed through home-manager
  environment.pathsToLink = [ "/share/zsh" ];

  networking.networkmanager = {
    enable = true;
    wifi.backend = "iwd";
  };

  zramSwap = {
    enable = true;
    algorithm = "zstd";
  };

  services.logind.settings.Login = {
    HandleLidSwitch = "suspend";
    HandleLidSwitchExternalPower = "suspend";
    HandleLidSwitchDocked = "ignore";
  };

  services.fstrim.enable = true;

  # gpg-agent gives gpg its passphrase prompt
  programs.gnupg.agent.enable = true;

  # Vial / QMK keyboards (3w6, piantor) without root
  hardware.keyboard.qmk.enable = true;
  services.udev.packages = [ pkgs.vial ];

  environment.systemPackages = with pkgs; [
    libnotify
    gnupg
    git
    wget
    curl
    file
    pciutils
    usbutils
    lm_sensors
    smartmontools
    qemu # + UEFI firmware, for the rune-linux VM
    OVMF
  ];
}
