# Dotfiles stay real files in this repo (home/dotfiles), linked out of the store: edit them in
# place, no rebuild needed, and apps can write their own settings back into git.
{ config, pkgs, ... }:

let
  dots = "${config.home.homeDirectory}/root_nix_files/home/dotfiles";
  link = name: config.lib.file.mkOutOfStoreSymlink "${dots}/${name}";
in
{
  home.file.".zshrc".source = link "zshrc";

  xdg.configFile = {
    # sourced at the end of the zshrc; pinned store paths, so it changes only with a rebuild
    "zsh-nix/plugins.zsh".text = ''
      ZSH_AUTOSUGGEST_STRATEGY=(history completion)
      ZSH_AUTOSUGGEST_BUFFER_MAX_SIZE=200
      ZSH_AUTOSUGGEST_MANUAL_REBIND=1   # faster prompts; widgets are bound once, here
      source ${pkgs.zsh-autosuggestions}/share/zsh-autosuggestions/zsh-autosuggestions.zsh
      source ${pkgs.zsh-syntax-highlighting}/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
    '';
    "zsh".source = link "zsh";
    "ghostty".source = link "ghostty";
    "helix".source = link "helix";
    "kak".source = link "kak";
    "kitty".source = link "kitty";
    # trex, the terminal, writes its own config; the cursor shaders are shared from here
    "trex/shaders".source = link "dinoterm/shaders";
    "yazi".source = link "yazi";
    "zed".source = link "zed";
    "htop".source = link "htop";
    "uv".source = link "uv";
    "hypr".source = link "hypr";   # Hyprland, hyprlock and hypridle
    "labwc".source = link "labwc"; # labwc: keys, theme, autostart (modules/labwc.nix)
    # bongobar's settings (config.toml); it reloads the moment the file is saved
    "bongobar".source = link "bongobar";
    # waypaper, the wallpaper picker: it writes the chosen image back into config.ini
    "waypaper".source = link "waypaper";
  };

  # labwc's theme, "bongo" (rc.xml): colours and titlebar buttons
  xdg.dataFile."themes/bongo".source = link "labwc-theme";

  # The cat paw cursors (dotfiles/cat-paw, drawn by its make.py). hypr/cursor.lua and
  # labwc/environment choose them; GTK apps go by the dconf setting.
  xdg.dataFile."icons/cat-paw".source = link "cat-paw/themes/cat-paw";
  xdg.dataFile."icons/cat-paw-right".source = link "cat-paw/themes/cat-paw-right";
  dconf.settings."org/gnome/desktop/interface" = {
    cursor-theme = "cat-paw";
    cursor-size = 48;
  };

  # NixOS's fontconfig reads ~/.local/share/fonts, not ~/.fonts: point one at the other
  # (Martian Mono VF and the other fonts copied over from Arch live in ~/.fonts)
  xdg.dataFile."fonts".source =
    config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/.fonts";
  fonts.fontconfig.enable = true;
}
