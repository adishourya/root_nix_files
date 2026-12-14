# Rust through rustup. Nix installs only rustup; its toolchains and components live in
# ~/.rustup, which a fresh machine doesn't have. Without a default toolchain and the
# rust-analyzer component, the `rust-analyzer` on PATH (rustup's proxy) fails and editors get
# no Rust completions (2026-12-14). Helix runs stable's rust-analyzer for every project
# (dotfiles/helix/languages.toml), so projects pinning another toolchain don't need it.
{ lib, pkgs, ... }:

{
  home.packages = [ pkgs.rustup ];

  # Idempotent, and only warns without a network, so an offline switch still works.
  home.activation.rustupToolchain = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    rustup=${pkgs.rustup}/bin/rustup
    if ! $rustup default >/dev/null 2>&1; then
      run $rustup default stable || echo "rustup: could not install stable (offline?)"
    fi
    if ! $rustup component list --installed --toolchain stable 2>/dev/null | grep -q '^rust-analyzer'; then
      run $rustup component add rust-analyzer --toolchain stable \
        || echo "rustup: could not add rust-analyzer (offline?)"
    fi
  '';
}
