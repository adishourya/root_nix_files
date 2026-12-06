# Hyprland (nixpkgs), the session at the GDM login (COSMIC, the other one, was removed the same
# day), added 2026-12-05: its default config (home/dotfiles/hypr/hyprland.lua, linked in home/dotfiles.nix)
# with my binds and monitors, starting the cykler-caelestia shell (flake input caelestia).
# Replaced Umbriel and its rune quickshell bar the same day.
{ config, inputs, pkgs, ... }:

let
  # the shell, with the caelestia CLI on its PATH; its fonts come with it. Patched with the bongo
  # cat (patches/caelestia-bongo.patch, made in ~/code/caelestia-bongo, branch bongo): a cat that
  # bangs the keyboard as you type, floating or docked in the bar with your words per minute.
  # Being patched, it builds locally; `nix flake update caelestia` may need the patch rebased.
  caelestia = inputs.caelestia.packages.${pkgs.stdenv.hostPlatform.system}.with-cli.overrideAttrs (o: {
    patches = (o.patches or [ ]) ++ [ ../patches/caelestia-bongo.patch ];
  });

  # the cat's key reader (bongo-keys/ in the patch, Rust): key presses and words per minute,
  # never which key; built from the same patched source
  bongoSrc = pkgs.applyPatches {
    name = "caelestia-bongo-src";
    src = inputs.caelestia;
    patches = [ ../patches/caelestia-bongo.patch ];
  };
  bongo-keys = pkgs.rustPlatform.buildRustPackage {
    pname = "bongo-keys";
    version = "0.1.0";
    src = "${bongoSrc}/bongo-keys";
    # changes only with bongo-keys/Cargo.lock (its dependencies)
    cargoHash = "sha256-0ZZvO3x4kYW5kl3LR+S/v/BSKfPZ5TlVw++ddTOdWCg=";
    meta.mainProgram = "bongo-keys";
  };
in
{
  # Hyprland, its session file and xdg-desktop-portal-hyprland
  programs.hyprland.enable = true;

  # Waking from sleep, the NVIDIA GPU comes back but Hyprland never redraws the panel: the
  # screen stays black while the session runs underneath (2026-12-06). A VT switch fixed it
  # (a fresh modeset), and so does turning the panel off and on, done here after every wake,
  # for each running Hyprland, as its user.
  powerManagement.resumeCommands =
    let
      hyprctl = "${config.programs.hyprland.package}/bin/hyprctl";
      runuser = "${pkgs.util-linux}/bin/runuser";
    in
    ''
      sleep 3  # after nvidia-resume, which ends ~1.4 s after the wake
      for sock in /run/user/*/hypr/*/.socket.sock; do
        [ -S "$sock" ] || continue
        dir=''${sock%/.socket.sock}
        sig=''${dir##*/}
        uid=$(${pkgs.coreutils}/bin/stat -c %u "$sock")
        user=$(${pkgs.coreutils}/bin/id -nu "$uid")
        hc="${runuser} -u $user -- env XDG_RUNTIME_DIR=/run/user/$uid ${hyprctl} -i $sig dispatch"
        $hc 'hl.dsp.dpms("off")'
        sleep 1
        $hc 'hl.dsp.dpms("on")'
      done
    '';

  environment.systemPackages = [
    caelestia
    # the media keys (binds.lua)
    pkgs.playerctl
    # how Caelestia reads and sets the backlight (its brightness slider; binds.lua's keys go
    # through it); it works through logind, so no root or video group
    pkgs.brightnessctl
    # what hypr/scripts run: screenshots, their clipboard copy, the keyboard light's pop-up
    pkgs.grim
    pkgs.slurp
    pkgs.wl-clipboard
    pkgs.libnotify
    # Files, the shell's file manager (general.apps.explorer in home/dotfiles/caelestia/shell.json);
    # it stayed when the COSMIC desktop went
    # pkgs.cosmic-files
    # the bongo cat's key presses (needs the input group, see the host)
    bongo-keys
  ];
}
