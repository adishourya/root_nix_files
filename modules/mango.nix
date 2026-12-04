# MangoWM, a second session next to COSMIC: pick "Mango" at the login screen. Bare for now (no
# shell or bar; spotlight on Alt+Space and Super+A/C/T/D/Q). Everything for it is in this file.
{ pkgs, ... }:

{
  # the session, plus xdg-desktop-portal-wlr/gtk set up for it
  programs.mango.enable = true;
  # mango-session.target, which the Mango config starts (home/dotfiles/mango/config.conf); a
  # shell's user service can hang off it so it only runs in Mango
  systemd.packages = [ pkgs.mango ];

  # ~/.config/mango: real files in the repo, editable without a rebuild, like the other dotfiles
  home-manager.users.adi = { config, ... }: {
    xdg.configFile."mango".source =
      config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/root_nix_files/home/dotfiles/mango";
  };
}
