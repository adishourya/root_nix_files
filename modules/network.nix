# Networking: NetworkManager with iwd for Wi-Fi, and the fix for Wi-Fi staying down after boot.
{ pkgs, ... }:

{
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
}
