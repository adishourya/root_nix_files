# Every NixOS module of this machine; the host (hosts/lenovoLaptop) imports this folder.
{
  imports = [
    ./nix.nix
    ./boot          # Limine menu and Plymouth splash in the workation look, quiet boot
    ./nvidia.nix    # discrete-only RTX 4070, suspend fixes
    ./python.nix    # nix-ld for uv Pythons, CUDA wheels and ~/.local/bin binaries
    ./system.nix    # zsh, zram, lid, gpg, Vial/QMK, tools
    ./network.nix   # NetworkManager + iwd, Wi-Fi boot race fix
    ./desktop.nix   # COSMIC, audio, Bluetooth, fonts, my panel applets
    ./gdm.nix       # login screen with the COSMIC wallpaper
    ./umbriel.nix   # Umbriel session (second compositor), Clia title bars
    ./hyprland.nix  # Hyprland session, default config + cykler-caelestia shell
    ./scripts.nix   # gens
  ];
}
