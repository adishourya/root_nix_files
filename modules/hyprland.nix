# Hyprland (nixpkgs), the main session at the GDM login (COSMIC stays as the other), added
# 2026-12-05: its default config (home/dotfiles/hypr/hyprland.lua, linked in home/dotfiles.nix)
# with my binds and monitors, starting the cykler-caelestia shell (flake input caelestia).
# Replaced Umbriel and its rune quickshell bar the same day.
{ inputs, pkgs, ... }:

let
  # the shell, with the caelestia CLI on its PATH; its fonts come with it
  caelestia = inputs.caelestia.packages.${pkgs.stdenv.hostPlatform.system}.with-cli;
in
{
  # Hyprland, its session file and xdg-desktop-portal-hyprland
  programs.hyprland.enable = true;

  environment.systemPackages = [
    caelestia
    # what the default config's keys run: Super+R launcher, brightness and media keys
    # (Super+Q's kitty is already installed; Super+E's dolphin is not, it pulls in KDE)
    pkgs.hyprlauncher
    pkgs.brightnessctl
    pkgs.playerctl
    # what hypr/scripts run: screenshots, their clipboard copy, and the volume/brightness pop-ups
    pkgs.grim
    pkgs.slurp
    pkgs.wl-clipboard
    pkgs.libnotify
  ];
}
