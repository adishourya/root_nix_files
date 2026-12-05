# COSMIC (System76), the fallback session next to Hyprland. Its module brings its apps (Files,
# Terminal, Edit, Settings, Store, ...), the keyring and file portals; my panel applets are added
# here. Its settings are linked in home/dotfiles.nix.
{ pkgs, inputs, ... }:

let
  # my panel applets (~/code/cosmic-applets-rune): workspace dots in place of COSMIC's numbers
  runeApplets = pkgs.callPackage "${inputs.cosmic-applets-rune}/package.nix" { };
in
{
  services.desktopManager.cosmic.enable = true;
  # system-wide, where cosmic-panel finds applets' .desktop files; placed in the panel by
  # home/dotfiles/cosmic/com.system76.CosmicPanel.Panel/v1/plugins_wings
  environment.systemPackages = [ runeApplets ];
}
