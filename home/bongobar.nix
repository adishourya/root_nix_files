# bongobar, the bar of both sessions (github.com/adishourya/bongobar, flake input bongobar):
# workspaces, clock, the bongo cats, Wi-Fi, battery, the notification server and its centre, the
# floating critters and the roaming cat. hyprland.lua and labwc/autostart start it;
# `bongobar ipc …` talks to the running one (binds.lua, labwc/rc.xml).
{ lib, pkgs, inputs, ... }:

let
  bongobar = pkgs.callPackage "${inputs.bongobar}/package.nix" { };
  hyprctl = "${pkgs.hyprland}/bin/hyprctl";
in
{
  home.packages = [ bongobar ];

  # After a rebuild that changes it, swap the running bar for the new one: stop the old and ask
  # each running Hyprland to start the new, so it gets the session's environment. Under any other
  # compositor (labwc) the new one starts with the old one's environment instead.
  home.activation.restartBongobar = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    stale=
    envs=$(${pkgs.coreutils}/bin/mktemp -d)
    for pid in $(${pkgs.procps}/bin/pgrep -x '.bongobar-wrapp' || true); do
      case "$(readlink /proc/$pid/exe 2>/dev/null)" in
        ${bongobar}/*) ;;
        *)
          if ! tr '\0' '\n' < /proc/$pid/environ 2>/dev/null | grep -q '^XDG_CURRENT_DESKTOP=.*Hyprland'; then
            cp /proc/$pid/environ "$envs/$pid" 2>/dev/null || true
          fi
          kill "$pid" 2>/dev/null && stale=1 || true ;;
      esac
    done
    if [ -n "$stale" ]; then
      sleep 0.5
      for f in "$envs"/*; do
        [ -f "$f" ] || continue
        ${pkgs.findutils}/bin/xargs -0 -a "$f" sh -c 'exec env -i "$@" ${pkgs.util-linux}/bin/setsid -f ${bongobar}/bin/bongobar >/dev/null 2>&1 </dev/null' sh || true
      done
    fi
    rm -rf "$envs"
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
