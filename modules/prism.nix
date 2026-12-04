# MangoWM with the Prism shell (pkgs/prism.nix), a second session next to COSMIC: pick "Mango"
# at the login screen. Everything for it is in this file, so removing its import removes it all.
# Prism's opt-in extras that reach into the rest of the system stay off: its keyring and PAM
# module (not built), greeter, polkit agent, charge-limit rule and screen-sharing portal.
{ pkgs, prism-src, ... }:

let
  prism = pkgs.callPackage ../pkgs/prism.nix { src = prism-src; };
in
{
  # the session, plus xdg-desktop-portal-wlr/gtk set up for it
  programs.mango.enable = true;
  # mango-session.target, which the Mango config starts (home/dotfiles/mango/config.conf)
  systemd.packages = [ pkgs.mango ];

  environment.systemPackages = [ prism ];
  fonts.packages = [ prism ]; # Pixelify Sans, Water Brush, Baloo 2 for its launcher and lock screen

  # the lock screen checks the password through /etc/pam.d/prism
  security.pam.services.prism = { };

  services.upower.enable = true; # battery levels in the bar

  # Prism's daemon, after its deploy/prismd.service, but tied to Mango's session target, so it
  # never starts under COSMIC and stops when Mango exits
  systemd.user.services.prismd = {
    description = "Prism Desktop Shell Daemon";
    documentation = [ "https://github.com/Hellcat5011/prism" ];
    partOf = [ "mango-session.target" ];
    after = [ "mango-session.target" ];
    wantedBy = [ "mango-session.target" ];
    # autostarted apps (spotlight's daemon among them) come after it, so they find its
    # notification server
    wants = [ "xdg-desktop-autostart.target" ];
    before = [ "xdg-desktop-autostart.target" ];
    path = [ "/run/wrappers" "/etc/profiles/per-user/%u" "/run/current-system/sw" ];
    serviceConfig = {
      ExecStart = "${prism}/bin/prismd";
      Restart = "always";
      RestartSec = "1s";
    };
  };

  # ~/.config/mango: real files in the repo, editable without a rebuild, like the other dotfiles
  home-manager.users.adi = { config, ... }: {
    xdg.configFile."mango".source =
      config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/root_nix_files/home/dotfiles/mango";
  };
}
