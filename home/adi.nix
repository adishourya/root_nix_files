{ config, pkgs, ... }:

let
  # Dotfiles stay real files in this repo, linked out of the store:
  # edit them in place, no rebuild needed, and apps can write their own settings.
  dots = "${config.home.homeDirectory}/root_nix_files/home/dotfiles";
  link = name: config.lib.file.mkOutOfStoreSymlink "${dots}/${name}";
in
{
  home.username = "adi";
  home.homeDirectory = "/home/adi";
  home.stateVersion = "26.11";

  home.packages = with pkgs; [
    # cli
    _7zz
    fd
    fzf
    ripgrep
    jq
    htop
    lazygit
    gh
    yazi
    rsync
    wget
    openssl # zshrc vault functions
    wl-clipboard
    cava
    # editors and language tools
    kakoune
    kakoune-lsp
    harper
    tinymist
    typst
    zed-editor
    # build
    cmake
    meson
    ninja
    gcc
    gnumake
    pkg-config
    gcc-arm-embedded
    blueprint-compiler
    rustup
    zig
    nodejs
    uv
    # apps
    kitty
    chromium
    brave
    vlc
    gnumeric
    qalculate-qt
    viewnior
    vial
    (hunspell.withDicts (d: [ d.en_GB-ise ]))
  ];

  home.file.".zshrc".source = link "zshrc";

  # sourced at the end of the zshrc; pinned store paths, so it changes only with a rebuild
  xdg.configFile."zsh-nix/plugins.zsh".text = ''
    ZSH_AUTOSUGGEST_STRATEGY=(history completion)
    ZSH_AUTOSUGGEST_BUFFER_MAX_SIZE=200
    ZSH_AUTOSUGGEST_MANUAL_REBIND=1   # faster prompts; widgets are bound once, here
    source ${pkgs.zsh-autosuggestions}/share/zsh-autosuggestions/zsh-autosuggestions.zsh
    source ${pkgs.zsh-syntax-highlighting}/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
  '';

  xdg.configFile = {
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
  };

  xdg.dataFile = {
    # NixOS's fontconfig reads ~/.local/share/fonts, not ~/.fonts: point one at the other
    # (Martian Mono VF and the other fonts copied over from Arch live in ~/.fonts)
    "fonts".source = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/.fonts";

    # runeterm's icon, straight from its repo (binary: ~/.local/bin/runeterm)
    "icons/hicolor/scalable/apps/runeterm.svg".source =
      config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/code/rune_ghostty/assets/runeterm.svg";
  };
  fonts.fontconfig.enable = true;

  # runeterm in the app launcher (same as the repo's assets/runeterm.desktop). Runs natively on
  # Wayland; GNOME needed it under XWayland because of a redraw stall, gone with GNOME (2026-12-04).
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

  programs.git = {
    enable = true;
    settings = {
      user.name = "Adi";
      user.email = "shourya.aditya10@gmail.com";
      credential."https://github.com".helper = [ "" "!${pkgs.gh}/bin/gh auth git-credential" ];
      credential."https://gist.github.com".helper = [ "" "!${pkgs.gh}/bin/gh auth git-credential" ];
    };
  };

  home.sessionVariables.EDITOR = "hx";

  programs.home-manager.enable = true;

}
