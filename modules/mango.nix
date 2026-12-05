# MangoWM, a second session next to COSMIC: pick "Mango" in GDM's session menu (the gear at the
# bottom right). Its shell is Prism (pkgs/prism.nix, from the flake input prism), whose daemon only
# runs inside Mango; keys follow my old Hyprland ones. Everything for it is in this file.
# Prism's opt-in extras that reach into the rest of the system stay off: its keyring and PAM
# module (not built), greeter, polkit agent, charge-limit rule and screen-sharing portal.
# History: Mango out and back on 2026-12-05 (with GDM); Prism tried 2026-12-04 under
# cosmic-greeter, where Mango itself never started, and back 2026-12-05.
{ pkgs, prism-src, ... }:

let
  prism = pkgs.callPackage ../pkgs/prism.nix { src = prism-src; };

  # Mango's own entry runs a bare `mango`. cosmic-greeter started it with greetd's minimal PATH,
  # where it isn't found (2026-12-04); from a console it worked. Like COSMIC's start-cosmic, go
  # through a login shell first, so Mango and everything it spawns get the full NixOS
  # environment whatever the login screen passes on.
  startMango = pkgs.writeShellScript "start-mango" ''
    if [ "$1" != --in-login-shell ]; then
      exec "''${SHELL:-${pkgs.bash}/bin/bash}" -l -c "$0 --in-login-shell"
    fi
    export XDG_CURRENT_DESKTOP="''${XDG_CURRENT_DESKTOP:-mango}"
    export XDG_SESSION_DESKTOP="''${XDG_SESSION_DESKTOP:-mango}"
    export XDG_SESSION_TYPE=wayland
    # its output (errors included) to the journal: journalctl --user -t mango
    exec ${pkgs.systemd}/bin/systemd-cat -t mango ${pkgs.mango}/bin/mango
  '';

  # the same Mango, with its session entry pointing at start-mango (no rebuild of Mango itself)
  mango = pkgs.symlinkJoin {
    name = "mango-session-${pkgs.mango.version}";
    paths = [ pkgs.mango ];
    postBuild = ''
      rm $out/share/wayland-sessions/mango.desktop
      sed 's|^Exec=.*|Exec=${startMango}|' ${pkgs.mango}/share/wayland-sessions/mango.desktop \
        > $out/share/wayland-sessions/mango.desktop
    '';
    passthru.providedSessions = [ "mango" ];
  };
in
{
  # the session, plus xdg-desktop-portal-wlr/gtk set up for it
  programs.mango = {
    enable = true;
    package = mango;
  };
  # mango-session.target, which the Mango config starts (home/dotfiles/mango/config.conf); a
  # shell's user service can hang off it so it only runs in Mango
  systemd.packages = [ pkgs.mango ];

  # Prism, plus grim + slurp for the Ctrl+Print screenshot (wpctl, playerctl, wl-copy are
  # already installed)
  environment.systemPackages = [ prism ] ++ (with pkgs; [ grim slurp ]);
  fonts.packages = [ prism ]; # Pixelify Sans, Water Brush, Baloo 2 for its launcher and lock screen

  # Prism's lock screen checks the password through /etc/pam.d/prism
  security.pam.services.prism = { };

  # Prism's optional extras (`prism-ctl deps`):
  # - plocate, for files in its Search. Its database where Prism reads its age (and plocate,
  #   built with this path, reads it too); refreshed hourly, or from Prism's Settings.
  services.locate = {
    enable = true;
    output = "/var/lib/plocate/plocate.db";
    interval = "hourly";
  };
  systemd.tmpfiles.rules = [ "d /var/lib/plocate 0755 root root -" ];
  # - online calendars: GNOME Online Accounts for the accounts, evolution-data-server for the
  #   events (Settings > Calendar Accounts). Receiving files over Bluetooth (obexd) was already
  #   there with bluez; only Prism's check needed pointing at it (pkgs/prism.nix).
  services.gnome.gnome-online-accounts.enable = true;
  services.gnome.evolution-data-server.enable = true;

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
