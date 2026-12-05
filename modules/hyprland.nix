# Hyprland (nixpkgs) as a third session at the GDM login, next to COSMIC and Umbriel, added
# 2026-12-05: its default config (home/dotfiles/hypr/hyprland.lua, linked in home/dotfiles.nix)
# with one change, starting the cykler-caelestia shell (flake input caelestia).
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
  ];
}
