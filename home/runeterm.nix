# runeterm, my terminal (binary: ~/.local/bin/runeterm, built from ~/code/rune_ghostty; see the
# README): its icon and its entry in the app launcher (same as the repo's assets/runeterm.desktop).
{ config, ... }:

{
  xdg.dataFile."icons/hicolor/scalable/apps/runeterm.svg".source =
    config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/code/rune_ghostty/assets/runeterm.svg";

  xdg.desktopEntries.runeterm = {
    name = "runeterm";
    genericName = "Terminal";
    comment = "A terminal built on Rune and libghostty-vt";
    exec = "${config.home.homeDirectory}/.local/bin/runeterm";
    icon = "runeterm";
    terminal = false;
    categories = [ "System" "TerminalEmulator" ];
    settings = {
      Keywords = "terminal;shell;tty;";
      StartupWMClass = "runeterm";
    };
  };
}
