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
    "runeterm".source = link "runeterm";
    "yazi".source = link "yazi";
    "zed".source = link "zed";
    "htop".source = link "htop";
    "uv".source = link "uv";
    "umbriel".source = link "umbriel";   # config.toml + scripts, hot-reloaded
    "quickshell".source = link "quickshell";   # the rune bar (qs -c rune), for Umbriel
    # dunst (the rune bar's and the key scripts' notices): only dunstrc, since the bar writes its
    # accent into dunstrc.d/ (50-rune-accent.conf), which stays a plain folder
    "dunst/dunstrc".source = link "dunst/dunstrc";
    "hypr".source = link "hypr";   # Hyprland: its default config + the caelestia shell
  }
  # COSMIC's settings, linked per folder: COSMIC Settings keeps writing into dotfiles/cosmic/,
  # so changes made in the app show up in git (commit them). Theme.* is what COSMIC reads;
  # Theme.*.Builder is what Settings edits and regenerates it from.
  # force: these replace the real folders COSMIC made before they were linked.
  // builtins.listToAttrs (map (name: {
    name = "cosmic/${name}";
    value = { source = link "cosmic/${name}"; force = true; };
  }) [
    "com.system76.CosmicTheme.Dark"         # accent and window border colour, gaps
    "com.system76.CosmicTheme.Dark.Builder"
    "com.system76.CosmicTheme.Light"
    "com.system76.CosmicTheme.Light.Builder"
    "com.system76.CosmicTheme.Mode"         # light/dark
    "com.system76.CosmicSettings.Shortcuts" # keyboard shortcuts (spotlight's keys)
    "com.system76.CosmicComp"               # window manager: tiling, keyboard repeat, ...
    "com.system76.CosmicPanel"              # which panels exist
    "com.system76.CosmicPanel.Panel"        # the top panel and its applets (workspace dots)
    "com.system76.CosmicPanel.Dock"         # the dock (off)
    "com.system76.CosmicAppletBattery"      # battery: the percentage as a number
  ]);

  # NixOS's fontconfig reads ~/.local/share/fonts, not ~/.fonts: point one at the other
  # (Martian Mono VF and the other fonts copied over from Arch live in ~/.fonts)
  xdg.dataFile."fonts".source =
    config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/.fonts";
  fonts.fontconfig.enable = true;
}
