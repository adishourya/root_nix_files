# MangoWM, a second session next to COSMIC: pick "Mango" in GDM's session menu (the gear at the
# bottom right). Bare for now (no shell or bar); keys follow my old Hyprland ones.
# Everything for it is in this file. Taken out on 2026-12-05 and back the same day with GDM.
{ pkgs, ... }:

let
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

  # what the key bindings call (screenshots, screen brightness); wpctl, playerctl and wl-copy
  # are already installed
  environment.systemPackages = with pkgs; [ grim slurp brightnessctl ];

  # ~/.config/mango: real files in the repo, editable without a rebuild, like the other dotfiles
  home-manager.users.adi = { config, ... }: {
    xdg.configFile."mango".source =
      config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/root_nix_files/home/dotfiles/mango";
  };
}
