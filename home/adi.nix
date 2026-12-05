{ config, lib, pkgs, spotlight-src, ... }:

let
  # Dotfiles stay real files in this repo, linked out of the store:
  # edit them in place, no rebuild needed, and apps can write their own settings.
  dots = "${config.home.homeDirectory}/root_nix_files/home/dotfiles";
  link = name: config.lib.file.mkOutOfStoreSymlink "${dots}/${name}";
  spotlight = pkgs.callPackage "${spotlight-src}/package.nix" { };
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
    spotlight # ~/code/spotlight: Super+A or Space apps, C clipboard, T files, D dict, Q calc
    (hunspell.withDicts (d: [ d.en_GB-ise ]))
  ];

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
  }
  # COSMIC's theme (accent and window border colour, active-hint width, gaps, light/dark mode)
  # and keyboard shortcuts, linked per folder: COSMIC Settings keeps writing into
  # dotfiles/cosmic/, so changes made in the app show up in git. Theme.* is what COSMIC reads;
  # Theme.*.Builder is what Settings edits and regenerates it from.
  # force: these replace the hand-made links set up before the first rebuild (2026-12-04).
  // builtins.listToAttrs (map (name: {
    name = "cosmic/${name}";
    value = { source = link "cosmic/${name}"; force = true; };
  }) [
    "com.system76.CosmicTheme.Dark"
    "com.system76.CosmicTheme.Dark.Builder"
    "com.system76.CosmicTheme.Light"
    "com.system76.CosmicTheme.Light.Builder"
    "com.system76.CosmicTheme.Mode"
    "com.system76.CosmicSettings.Shortcuts"
    "com.system76.CosmicComp"
  ]);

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
  # spotlight waits hidden from login so Super+Space opens it instantly (the shortcut is in
  # dotfiles/cosmic/com.system76.CosmicSettings.Shortcuts/v1/custom)
  home.file.".config/autostart/spotlight.desktop".text = ''
    [Desktop Entry]
    Type=Application
    Name=spotlight
    Exec=spotlight daemon
    NoDisplay=true
  '';

  # spotlight stays running, and every key press goes to the running one: after a rebuild that
  # changes it, stop the old one, or the keys keep talking to old code (2026-12-04). The next
  # key press starts the new one.
  home.activation.restartSpotlight = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    for pid in $(${pkgs.procps}/bin/pgrep -f '/bin/[.]spotlight-wrapped' || true); do
      case "$(readlink /proc/$pid/exe 2>/dev/null)" in
        ${spotlight}/*) ;;
        *) kill "$pid" 2>/dev/null || true ;;
      esac
    done
  '';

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
