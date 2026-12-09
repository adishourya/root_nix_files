# bongobar, Hyprland's bar (github.com/adishourya/bongobar, flake input bongobar): workspaces,
# clock, the bongo cats, Wi-Fi, battery, the notification server and its centre, the floating
# critters and the roaming cat.
# hyprland.lua starts it; `bongobar ipc …` talks to the running one (binds.lua).
{ lib, pkgs, inputs, ... }:

let
  bongobar = pkgs.callPackage "${inputs.bongobar}/package.nix" { };
  hyprctl = "${pkgs.hyprland}/bin/hyprctl";
in
{
  home.packages = [ bongobar ];

  # After a rebuild that changes it, swap the running bar for the new one: stop the old and ask
  # each running Hyprland to start the new, so it gets the session's environment.
  home.activation.restartBongobar = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    stale=
    for pid in $(${pkgs.procps}/bin/pgrep -f '/bin/[.]bongobar-wrapped' || true); do
      case "$(readlink /proc/$pid/exe 2>/dev/null)" in
        ${bongobar}/*) ;;
        *) kill "$pid" 2>/dev/null && stale=1 || true ;;
      esac
    done
    if [ -n "$stale" ]; then
      sleep 0.5
      for sock in /run/user/$(id -u)/hypr/*/.socket.sock; do
        [ -S "$sock" ] || continue
        sig=''${sock%/.socket.sock}; sig=''${sig##*/}
        XDG_RUNTIME_DIR=/run/user/$(id -u) ${hyprctl} -i "$sig" dispatch 'hl.dsp.exec_cmd("bongobar")' >/dev/null || true
      done
    fi
  '';
}
