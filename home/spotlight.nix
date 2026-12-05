# spotlight, my launcher (~/code/spotlight, flake input spotlight): Super+A or Space apps,
# C clipboard, T files, D dict, Q calc (the keys are in
# dotfiles/cosmic/com.system76.CosmicSettings.Shortcuts/v1/custom).
{ lib, pkgs, inputs, ... }:

let
  spotlight = pkgs.callPackage "${inputs.spotlight}/package.nix" { };
in
{
  home.packages = [ spotlight ];

  # waits hidden from login, so its keys open it instantly
  home.file.".config/autostart/spotlight.desktop".text = ''
    [Desktop Entry]
    Type=Application
    Name=spotlight
    Exec=spotlight daemon
    NoDisplay=true
  '';

  # spotlight stays running, and every key press goes to the running one: after a rebuild that
  # changes it, stop the old one, or the keys keep talking to old code (2026-12-04). The next
  # key press starts the new one.
  home.activation.restartSpotlight = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    for pid in $(${pkgs.procps}/bin/pgrep -f '/bin/[.]spotlight-wrapped' || true); do
      case "$(readlink /proc/$pid/exe 2>/dev/null)" in
        ${spotlight}/*) ;;
        *) kill "$pid" 2>/dev/null || true ;;
      esac
    done
  '';
}
