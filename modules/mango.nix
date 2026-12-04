# MangoWM, a second session next to COSMIC: pick "Mango" at the login screen. Bare for now (no
# shell or bar; spotlight on Alt+Space and Super+A/C/T/D/Q). Everything for it is in this file.
{ pkgs, ... }:

let
  # cosmic-greeter runs a session's Exec= through `env`, with greetd's bare PATH (coreutils,
  # systemd): Mango's own entry says just `mango`, which isn't found there, so the session ended
  # at once (2026-12-04); from a console it worked. Like COSMIC's start-cosmic, go through a login
  # shell first, so Mango and everything it spawns get the full NixOS environment.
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

  # ~/.config/mango: real files in the repo, editable without a rebuild, like the other dotfiles
  home-manager.users.adi = { config, ... }: {
    xdg.configFile."mango".source =
      config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/root_nix_files/home/dotfiles/mango";
  };
}
