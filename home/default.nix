# home-manager for adi: who I am, and one file per area.
{ ... }:

{
  imports = [
    ./packages.nix   # user programs
    ./dotfiles.nix   # links into home/dotfiles (zsh, editors, terminals, Hyprland, Caelestia), fonts
    ./spotlight.nix  # the launcher (~/code/spotlight)
    ./runeterm.nix   # the terminal's launcher entry (~/.local/bin/runeterm)
    ./git.nix
    ./loaf.nix
  ];

  # username and home folder come from users.users.adi (home-manager's NixOS module)
  home.stateVersion = "26.11";

  home.sessionVariables.EDITOR = "hx";
}
