# Rex (superlogical.com/rex): the server that keeps every terminal of trex's, so sessions
# outlive its windows, a logout and (their layout and programs) a reboot. `rex` is its command.
# Linger (hosts/*/configuration.nix) starts it at boot.
{ config, inputs, ... }:

{
  imports = [ inputs.rex.homeManagerModules.default ];

  # the command, its terminfo (xterm-rex) and the guard that keeps ssh from sending that name to
  # machines that don't know it
  programs.rex.enable = true;
  services.rex.enable = true;

  # writes ~/.ssh/config, which the guard needs
  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;
  };

  # keys, actions and what restarts after a reboot; `rex config reload` (or Alt+R) reads it again
  xdg.configFile."rex/init.lua".source =
    config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/root_nix_files/home/dotfiles/rex/init.lua";

  # runs a program in a split below, closed with Esc, q or Enter: helix's code lenses
  home.file.".local/bin/rex-below".source =
    config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/root_nix_files/home/dotfiles/rex/rex-below";
}
