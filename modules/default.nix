# Every NixOS module of this machine; the host (hosts/lenovoLaptop) imports this folder.
{
  imports = [
    ./nix.nix
    ./boot          # Limine menu and Plymouth splash in the workation look, quiet boot
    ./nvidia.nix    # discrete-only RTX 4070, suspend fixes
    ./python.nix    # nix-ld for uv Pythons, CUDA wheels and ~/.local/bin binaries
    ./system.nix    # zsh, zram, lid, gpg, Vial/QMK, tools
    ./network.nix   # NetworkManager + iwd, Wi-Fi boot race fix
    ./desktop.nix   # audio, Bluetooth, power, printing, fonts: for every session
    ./gdm.nix       # login screen with the workation picture
    ./hyprland.nix  # Hyprland session + cykler-caelestia shell (main)
    ./cosmic.nix    # COSMIC session (fallback) + my panel applets
    ./scripts.nix   # gens
  ];
}
