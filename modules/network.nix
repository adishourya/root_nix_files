# Networking: NetworkManager, with wpa_supplicant for Wi-Fi (its default).
#
# It used iwd until 2026-12-07. Through NetworkManager, iwd can't join WPA2-Enterprise (802.1X)
# networks such as eduroam / UMnet from any settings UI: NetworkManager refuses them with
# "802.1x connections must have IWD provisioning files" unless a hand-written
# /var/lib/iwd/<ssid>.8021x exists. With wpa_supplicant, the usual sign-in dialogs (COSMIC
# Settings, the shell, nmcli) work for them.
#
# Gone with iwd: the boot fix for Wi-Fi staying down (2026-12-04), which started iwd only once
# wlan0 existed (NetworkManager had reached wlan0 a few ms too early and then never had iwd
# connect). If Wi-Fi stays down after boot again, look at that first.
{ ... }:

{
  networking.networkmanager = {
    enable = true;
    # warnings only by default; INFO shows each connection step, to tell why Wi-Fi didn't come up
    logLevel = "INFO";
  };

  # Tailscale, to reach my other devices from here (trex's Remote Hosts lists them). Sign in
  # once with `sudo tailscale up`. Letting them reach this machine's terminals is Rex's own
  # built-in Tailscale: trex, Settings, Server.
  services.tailscale.enable = true;
}
