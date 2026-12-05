# home-manager for adi: who I am, and one file per area.
{ ... }:

{
  imports = [
    ./packages.nix   # user programs
    ./dotfiles.nix   # links into home/dotfiles (zsh, editors, terminals, COSMIC settings), fonts
    ./spotlight.nix  # the launcher (~/code/spotlight)
    ./runeterm.nix   # the terminal's launcher entry (~/.local/bin/runeterm)
    ./git.nix
  ];

  home.username = "adi";
  home.homeDirectory = "/home/adi";
  home.stateVersion = "26.11";

  home.sessionVariables.EDITOR = "hx";

  programs.home-manager.enable = true;
}
