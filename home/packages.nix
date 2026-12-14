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
    # rustup: in rust.nix, with its toolchain setup
    zig
    nodejs
    uv
    python3 # scripts outside uv projects (e.g. ~/code/claude_blogs/build.sh)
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
