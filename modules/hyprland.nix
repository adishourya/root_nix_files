# Hyprland (nixpkgs), the session at the GDM login (COSMIC, the other one, was removed the same
# day), added 2026-12-05: its default config (home/dotfiles/hypr/hyprland.lua, linked in home/dotfiles.nix)
# with my binds and monitors. The bar is bongobar (home/bongobar.nix), which replaced the
# Caelestia shell on 2026-12-09; what else Caelestia did is here: hyprlock + hypridle (lock and
# idle), swaybg (wallpaper) and polkit-gnome (password prompts). Every one but hyprlock draws on
# the CPU, so none of them loads the NVIDIA GL driver for the whole session; hyprlock runs only
# while the screen is locked.
{ config, pkgs, ... }:

let
  # the polkit agent under a short name, for hyprland.lua to start
  polkit-agent = pkgs.writeShellScriptBin "polkit-agent"
    "exec ${pkgs.polkit_gnome}/libexec/polkit-gnome-authentication-agent-1";
in
{
  # Hyprland, its session file and xdg-desktop-portal-hyprland
  programs.hyprland.enable = true;

  # hyprlock with its PAM entry; it also turns on hypridle, a systemd user service on
  # graphical-session.target that reads ~/.config/hypr/hypridle.conf
  programs.hyprlock.enable = true;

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
    pkgs.swaybg
    # the wallpaper picker: thumbnails of ~/Pictures/Wallpapers, sets the one clicked through swaybg
    pkgs.waypaper
    polkit-agent
    # the media keys (binds.lua)
    pkgs.playerctl
    # the backlight keys (hypr/scripts/brightness.sh); it works through logind, so no root or
    # video group
    pkgs.brightnessctl
    # what hypr/scripts run: screenshots, their clipboard copy, the meters' notifications
    pkgs.grim
    pkgs.slurp
    pkgs.wl-clipboard
    pkgs.libnotify
    # pkgs.cosmic-files
    # COSMIC's Settings for Wi-Fi/networks and Bluetooth, which I preferred to Caelestia's own
    # (2026-12-07): `cosmic-settings wireless|network|bluetooth` opens a page. It talks to
    # NetworkManager and BlueZ over D-Bus, so it works outside COSMIC; its desktop entries say
    # OnlyShowIn=COSMIC, so launchers may hide them.
    pkgs.cosmic-settings
  ];
}
