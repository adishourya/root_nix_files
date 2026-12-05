# Umbriel, a wlroots compositor (github:noctalia-dev/umbriel, flake input umbriel), as a second
# session next to COSMIC: pick it at the GDM login. Added 2026-12-05. Its config is
# home/dotfiles/umbriel/config.toml (linked in home/dotfiles.nix): keybinds from hyprland-rune,
# Clia Openbox title bars. The bar is the rune quickshell shell (home/dotfiles/quickshell/rune,
# ported from ~/code/hyprland-rune); Noctalia and pleamar were tried and dropped the same day.
{ inputs, pkgs, ... }:

{
  # Umbriel's module, with the package patched for SVG title-bar buttons
  imports = [ inputs.umbriel-svg-buttons.nixosModules.default ];

  # installs it, registers the session and sets up xdg-desktop-portal-umbriel
  programs.umbriel.enable = true;

  # the project's prebuilt binaries (that's why the input does not follow our nixpkgs)
  nix.settings = {
    substituters = [ "https://noctalia.cachix.org" ];
    trusted-public-keys = [ "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4=" ];
  };

  environment.systemPackages = with pkgs; [
    # the rune bar (`qs -c rune`) and the notices it and the key scripts send; both started by
    # Umbriel's autostart (config.toml), so they stay out of COSMIC
    quickshell
    dunst
    libnotify
    # what the rune bar runs: launcher and Files (search, calc, clipboard, previews, opening,
    # trash), idle check, dictionary
    fd fzf libqalculate cliphist wl-clipboard
    poppler-utils ffmpeg file glib xdg-utils
    python3 pulseaudio
    hunspell hunspellDicts.en_GB-ise
    # the screenshot binds (home/dotfiles/umbriel/scripts)
    grim slurp
  ];
}
