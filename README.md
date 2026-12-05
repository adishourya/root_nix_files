# root_nix_files

NixOS config for `lenovoLaptop` (Legion Slim 5 16ARP9, RTX 4070, dGPU only): a flake with home-manager.
`/etc/nixos` is a symlink to this folder.

| Path | What |
|---|---|
| `flake.nix` | inputs (nixpkgs 26.11, home-manager, my repo spotlight, the cykler-caelestia shell); every module gets them as `inputs` |
| `hosts/lenovoLaptop/` | what's particular to this machine: hostname, locale, user, the generated hardware config |
| `modules/` | NixOS, one file per area, all listed in `modules/default.nix` |
| `modules/nix.nix` | flakes, unfree, store optimisation, weekly GC |
| `modules/boot/` | Limine menu (the workation picture, Martian Mono as a bitmap font) and Plymouth splash (the workation video on a loop), quiet boot; sources in `assets/workation/` |
| `modules/nvidia.nix` | open driver, suspend/resume services, S0ix |
| `modules/python.nix` | nix-ld libraries (uv Pythons, torch CUDA wheels, `~/.local/bin` binaries), CUDA cache |
| `modules/system.nix` | zsh, zram, lid, fstrim, gpg agent, Vial/QMK udev, qemu |
| `modules/network.nix` | NetworkManager + iwd, and the Wi-Fi boot race fix |
| `modules/desktop.nix` | audio, Bluetooth, power profiles, printing, keyring, file portals, flatpak, fonts |
| `modules/gdm.nix` | GDM login screen with the workation picture |
| `modules/hyprland.nix` | Hyprland + the cykler-caelestia shell, with my bongo-cat patch (`patches/`) |
| `modules/scripts.nix` | `gens`: pick old generations in fzf and delete them |
| `home/` | home-manager, one file per area, imported by `home/default.nix`: packages, dotfiles links, spotlight, runeterm, git |
| `home/dotfiles/` | real config files, linked out of the store: edit them in place, no rebuild needed |
| `home/dotfiles/hypr/` | Hyprland: monitors, my binds, Caelestia's look (`look.lua`), window and workspace rules, lid |
| `home/dotfiles/caelestia/` | the shell's settings; its settings window writes here, so commit what it changes |
| `patches/caelestia-bongo.patch` | the bongo cat for Caelestia, from [adishourya/cykler-caelestia](https://github.com/adishourya/cykler-caelestia) (branch `bongo`) |

## Apply

```bash
rebuild        # = nixos-rebuild switch --flake ~/root_nix_files#lenovoLaptop --sudo
```

New files must be `git add`ed before a rebuild (flakes ignore untracked files).
Update: `nix flake update`, then `rebuild`. Roll back: pick an older generation in the boot menu.

One input is a local repo on this machine (`git+file:///home/adi/code/spotlight`). Elsewhere the
flake won't build until it points at its GitHub copy.

## Fonts

Fonts in nixpkgs go in `fonts.packages` (`modules/desktop.nix`). Font files of my own (several
are commercial, so they're not in this repo) live in `~/.fonts`, which `home/dotfiles.nix` links
to `~/.local/share/fonts` because NixOS's fontconfig doesn't read `~/.fonts`; after adding one,
`fc-cache -f`.

## Binaries in ~/.local/bin

Prebuilt binaries run through nix-ld. If one fails with a missing `.so`, add its package to
`programs.nix-ld.libraries` in `modules/python.nix`. A binary built in a `nix-shell` should be pointed
at the nix-ld loader so garbage collection can't break it:
`patchelf --set-interpreter /lib64/ld-linux-x86-64.so.2 --remove-rpath <binary>`.

runeterm: `cd ~/code/rune_ghostty && nix-shell -p cargo rustc pkg-config rustPlatform.bindgenHook libxkbcommon wayland`,
then `export PKG_CONFIG_PATH_x86_64_unknown_linux_gnu=$PWD/vendor/ghostty-vt/lib/pkgconfig:$PKG_CONFIG_PATH_x86_64_unknown_linux_gnu`
(the Nix pkg-config wrapper ignores plain `PKG_CONFIG_PATH`), `cargo build --release -p runeterm`, copy and patchelf as above.
