# User programs. spotlight is added in spotlight.nix.
{ pkgs, ... }:

{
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
}
