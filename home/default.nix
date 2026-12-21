# home-manager for adi: who I am, and one file per area.
{ ... }:

{
  imports = [
    ./packages.nix   # user programs
    ./dotfiles.nix   # links into home/dotfiles (zsh, editors, terminals, Hyprland), fonts
    ./spotlight.nix  # the launcher (~/code/spotlight)
    ./runeterm.nix   # the terminal's launcher entry (~/.local/bin/runeterm)
    ./git.nix
    ./rust.nix     # rustup, its default toolchain and rust-analyzer
    ./loaf.nix
    ./pdfterm.nix  # PDF viewer in the terminal
    ./bongobar.nix # Hyprland's bar and notifications
    ./claude-launch.nix # the home screen `claude` opens
    ./launcher-entries.nix # Piantor Remap/Typing, COSMIC Settings
  ];

  # username and home folder come from users.users.adi (home-manager's NixOS module)
  home.stateVersion = "26.11";

  home.sessionVariables.EDITOR = "hx";
}
