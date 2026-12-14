# Launcher entries for apps that have none on this system.
# - Piantor Remap / Typing: the keyboard's web pages (~/code/piantor-config/launch.sh). They are the
#   same entries as that repo's install.sh, whose udev part NixOS already covers
#   (hardware.keyboard.qmk in modules/system.nix).
# - COSMIC Settings: installed in modules/hyprland.nix, but its own entries say OnlyShowIn=COSMIC,
#   so launchers hide it under Hyprland and labwc. This copy has no OnlyShowIn.
{ config, ... }:

let
  piantor = "${config.home.homeDirectory}/code/piantor-config";
in
{
  xdg.desktopEntries.piantor-remap = {
    name = "Piantor Remap";
    comment = "Remap keys, combos and lighting on the Piantor Pro BT live";
    exec = "${piantor}/launch.sh";
    icon = "input-keyboard";
    terminal = false;
    categories = [ "Utility" ];
    settings.Keywords = "keyboard;keymap;remap;piantor;combos;";
  };

  xdg.desktopEntries.piantor-typing = {
    name = "Piantor Typing";
    comment = "Typing test showing the key, layer, finger and combo for each character on the Piantor";
    exec = "${piantor}/launch.sh typing";
    icon = "input-keyboard";
    terminal = false;
    categories = [ "Utility" ];
    settings.Keywords = "typing;keyboard;piantor;wpm;combos;";
  };

  xdg.desktopEntries.cosmic-settings = {
    name = "COSMIC Settings";
    genericName = "Settings";
    comment = "Wi-Fi, Bluetooth, displays and other settings";
    exec = "cosmic-settings";
    icon = "com.system76.CosmicSettings";
    terminal = false;
    categories = [ "Settings" ];
    settings.Keywords = "settings;preferences;wifi;network;bluetooth;cosmic;";
  };
}
