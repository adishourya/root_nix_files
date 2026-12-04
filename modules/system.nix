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
    # warnings only by default; INFO shows each connection step, to tell why Wi-Fi didn't come up
    logLevel = "INFO";
  };

  # Wi-Fi sometimes stayed down after boot (2026-12-04): NetworkManager reached wlan0 a few ms
  # after the driver created it ("error setting IPv4 forwarding: No such file or directory")
  # and then never had iwd connect. Start iwd once wlan0 is fully there (its sysctl folder is
  # what NetworkManager tripped on), and NetworkManager after iwd. The wait gives up after 10 s
  # and starts iwd anyway, so a missing Wi-Fi card can never hold up the network (wired too).
  systemd.services.iwd.serviceConfig.ExecStartPre = [
    "${pkgs.bash}/bin/bash -c 'for i in $(${pkgs.coreutils}/bin/seq 100); do [ -e /proc/sys/net/ipv4/conf/wlan0 ] && exit 0; ${pkgs.coreutils}/bin/sleep 0.1; done; exit 0'"
  ];
  systemd.services.NetworkManager = {
    wants = [ "iwd.service" ];
    after = [ "iwd.service" ];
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
