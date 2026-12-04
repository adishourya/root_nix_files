# root_nix_files

NixOS config for `lenovoLaptop` (Legion Slim 5 16ARP9, RTX 4070, dGPU only): a flake with home-manager.
`/etc/nixos` is a symlink to this folder.

| Path | What |
|---|---|
| `flake.nix` | nixpkgs 26.11 + home-manager, output `nixosConfigurations.lenovoLaptop` |
| `hosts/lenovoLaptop/` | host settings and the generated hardware config |
| `modules/nvidia.nix` | open driver, suspend/resume services, S0ix |
| `modules/python.nix` | nix-ld libraries (uv Pythons, torch CUDA wheels, `~/.local/bin` binaries), CUDA cache |
| `modules/desktop.nix` | COSMIC and its login screen, audio, Bluetooth, power profiles, flatpak, fonts |
| `modules/system.nix` | zsh, NetworkManager + iwd, zram, lid, gpg agent, Vial/QMK udev, qemu |
| `home/adi.nix` | home-manager: user packages, git, links to `home/dotfiles` |
| `home/dotfiles/` | real config files, linked out of the store: edit them in place, no rebuild needed |
| `home/dotfiles/cosmic/` | COSMIC theme (colours, window border, gaps) and keyboard shortcuts; COSMIC Settings writes here, so commit what it changes |

## Apply

```bash
rebuild        # = nixos-rebuild switch --flake ~/root_nix_files#lenovoLaptop --sudo
```

New files must be `git add`ed before a rebuild (flakes ignore untracked files).
Update: `nix flake update`, then `rebuild`. Roll back: pick an older generation in the boot menu.

## Binaries in ~/.local/bin

Prebuilt binaries run through nix-ld. If one fails with a missing `.so`, add its package to
`programs.nix-ld.libraries` in `modules/python.nix`. A binary built in a `nix-shell` should be pointed
at the nix-ld loader so garbage collection can't break it:
`patchelf --set-interpreter /lib64/ld-linux-x86-64.so.2 --remove-rpath <binary>`.

runeterm: `cd ~/code/rune_ghostty && nix-shell -p cargo rustc pkg-config rustPlatform.bindgenHook libxkbcommon wayland`,
then `export PKG_CONFIG_PATH_x86_64_unknown_linux_gnu=$PWD/vendor/ghostty-vt/lib/pkgconfig:$PKG_CONFIG_PATH_x86_64_unknown_linux_gnu`
(the Nix pkg-config wrapper ignores plain `PKG_CONFIG_PATH`), `cargo build --release -p runeterm`, copy and patchelf as above.
