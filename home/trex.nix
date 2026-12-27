# trex, my terminal (binary: ~/.local/bin/trex, built from ~/code/trex; see the
# README): its icon and its entry in the app launcher (same as the repo's assets/trex.desktop).
{ config, ... }:

{
  xdg.dataFile."icons/hicolor/scalable/apps/trex.svg".source =
    config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/code/trex/assets/trex.svg";

  xdg.desktopEntries.trex = {
    name = "trex";
    genericName = "Terminal";
    comment = "A fast terminal on GPUI, libghostty-vt and Rex";
    exec = "${config.home.homeDirectory}/.local/bin/trex";
    icon = "trex";
    terminal = false;
    categories = [ "System" "TerminalEmulator" ];
    settings = {
      Keywords = "terminal;shell;tty;";
      StartupWMClass = "trex";
    };
  };
}
