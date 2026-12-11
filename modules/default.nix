# Every NixOS module of this machine; the host (hosts/lenovoLaptop) imports this folder.
{
  imports = [
    ./nix.nix
    ./boot          # Limine menu and Plymouth splash in the workation look, quiet boot
    ./nvidia.nix    # discrete-only RTX 4070, suspend fixes
    ./python.nix    # nix-ld for uv Pythons, CUDA wheels and ~/.local/bin binaries
    ./system.nix    # zsh, zram, lid, gpg, Vial/QMK, tools
    ./network.nix   # NetworkManager (wpa_supplicant, for eduroam/UMnet)
    ./desktop.nix   # audio, Bluetooth, power, printing, keyring, portals, fonts
    ./gdm.nix       # login screen with the workation picture
    ./hyprland.nix  # Hyprland session, lock, idle, wallpaper, polkit (the bar: home/bongobar.nix)
    ./labwc.nix     # labwc session, the other one at the login: titlebars, same keys and bar
    ./scripts.nix   # gens
  ];
}
