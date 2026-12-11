# labwc, a second session at the GDM login beside Hyprland (added 2026-12-11): a floating window
# manager with titlebars, set up like the Hyprland session (home/dotfiles/labwc, linked in
# home/dotfiles.nix). bongobar runs in both; here it takes workspaces from ext-workspace-v1.
# What hypridle and hyprland.lua do there, the autostart does here with swayidle, wlopm and
# wlr-randr; hyprlock locks in both.
{ pkgs, ... }:

{
  # labwc, its session file, xdg-desktop-portal-wlr (screen sharing) and the gtk portal
  programs.labwc.enable = true;

  environment.systemPackages = [
    pkgs.swayidle  # idle: lock, panel off (labwc/autostart)
    pkgs.wlopm     # panel off and on
    pkgs.wlr-randr # monitor modes and scale
    pkgs.jq        # reading wlr-randr's monitor list
  ];
}
