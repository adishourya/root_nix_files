# root_nix_files

My NixOS setup: **Hyprland** with the **[Caelestia](https://github.com/caelestia-dots/shell)
shell** ([cykler01's fork](https://github.com/cykler01/cykler-caelestia)), and a bongo cat that
types along with me. One flake with home-manager, for a Legion Slim 5 16ARP9 (RTX 4070, dGPU only).

![The desktop: Caelestia's bar along the bottom, its dashboard open at the top, the bongo cat in the corner](assets/screenshots/desktop.jpg)

## The bongo cat

Caelestia's dashboard has a bongo cat that plays along with music. Here it's its own widget, and
it bangs the keyboard **whenever you type**, in any app:

| Floating | Docked in the bar |
|---|---|
| ![The bongo cat peeking over the bar](assets/screenshots/bongo-floating.png) | ![The docked cat in the bar, showing 55 wpm](assets/screenshots/bongo-docked.png) |
| Sits above windows; drag it anywhere, it remembers where | Right-click the cat to dock it: it shows your typing speed in **words per minute**; click to float it again |

- Every key press swaps paws; both paws go up when you stop.
- WPM is the typing-test measure: characters typed (Backspace takes one back; Shift, arrows
  and Ctrl/Alt/Super shortcuts don't count) over five per word, against the time spent typing in
  the last 30 seconds, so a pause doesn't drag it down. It shows 0 five seconds after you stop.
- `caelestia-shell ipc call bongo dock|float|toggle`, for a keybind.
- Its position and docked state persist in `~/.local/state/caelestia/bongo.json`.

**How it sees your keys:** Wayland doesn't give an app the keys typed into other windows, so the
cat's helper, `bongo-keys` (Rust), reads the keyboards directly. That needs your user in the
**`input` group**, and it means any program you run could read raw key events. The helper only
ever tells the shell *that* a key went down and the speed, never which key.

The code is on the `bongo` branch of
[adishourya/cykler-caelestia](https://github.com/adishourya/cykler-caelestia/tree/bongo): QML
(`services/Bongo.qml`, `modules/bongo/`, `modules/bar/components/BongoChip.qml`) and the helper
(`bongo-keys/`).
[`patches/caelestia-bongo.patch`](patches/caelestia-bongo.patch) is the same change as a patch.

## Use it

### Just the bongo cat

On top of cykler-caelestia: run the `bongo` branch, or apply the patch to the revision this
flake pins (`flake.lock`). With Nix, the way `modules/hyprland.nix` does it:

```nix
caelestia = inputs.caelestia.packages.${system}.with-cli.overrideAttrs (o: {
  patches = (o.patches or [ ]) ++ [ ./caelestia-bongo.patch ];
});
```

The helper has to be on the shell's `PATH`: `cargo build --release` in `bongo-keys/` and copy
`target/release/bongo-keys` somewhere like `~/.local/bin`, or build it with Nix as
`modules/hyprland.nix` does. Then add yourself to the `input` group and log in again. The cat floats
in the bottom-right corner; the bar entry appears next to the clock by itself.

### The Hyprland config

[`home/dotfiles/hypr/`](home/dotfiles/hypr) is a Lua config (Hyprland 0.57+) and works without
NixOS: copy it to `~/.config/hypr`.

| File | What |
|---|---|
| `hyprland.lua` | Hyprland's default config with my monitors and env, starting the shell and spotlight |
| `look.lua` | Caelestia's look (from [caelestia-dots](https://github.com/caelestia-dots/caelestia)): thin accent border, gaps, rounding, blur, animations, coloured from the shell's scheme |
| `binds.lua` | my keys (below) |
| `rules.lua` | window rules; workspaces 1–5 on an external monitor and 6–10 on the laptop, rearranged when monitors come and go |
| `lid.lua` | docked: closing the lid turns the laptop panel off (its workspaces move over) instead of sleeping |
| `solo.lua` | no border on a lone window while the laptop has no external monitor |
| `scripts/` | volume, mic, keyboard light and screenshots (volume, mic and brightness show Caelestia's sliders) |

Things you'll want to change: the monitor in `hyprland.lua` (`eDP-1`, 2560x1600), the terminal
in `binds.lua` (`runeterm`, my own), and the launcher keys, which use
[spotlight](https://github.com/adishourya/spotlight), my launcher.

Caelestia's own settings are in [`home/dotfiles/caelestia/shell.json`](home/dotfiles/caelestia/shell.json)
(`~/.config/caelestia`): bottom bar, Martian Grotesk (not included: install it or pick another font), no bottom text.

#### Keys

`Super` plus:

| Key | Does | Key | Does |
|---|---|---|---|
| Return | terminal | X | close window |
| A | apps (spotlight) | F / Shift+F | fullscreen / maximize |
| T | find file | Shift+T | float |
| Q | calculator | W / P | toggle split / pseudotile |
| D | dictionary | H J K L | focus |
| C | clipboard history | Shift+H J K L | move window |
| Shift+P | Caelestia's screenshot tool | Ctrl+H J K L | focus monitor |
| B | keyboard light | 1–0 / Shift+1–0 | workspace / move to it |
| Shift+E | quit Hyprland | scroll | next / previous workspace |

Print takes a region screenshot (Ctrl+Print the whole screen), and the media, volume and
brightness keys work.

### The whole NixOS config

It's made for this one laptop, so read before you copy:

- `hosts/lenovoLaptop/` is this machine's hardware, user (`adi`) and locale.
- `modules/nvidia.nix` is an RTX 4070 in discrete-only mode, with its suspend fixes.
- The `spotlight` input points at a local checkout (`git+file:///home/adi/code/spotlight`):
  change it to `github:adishourya/spotlight` (`flake = false`) or the flake won't build.

Then `nixos-rebuild switch --flake .#<your host>`. Sessions come from GDM, which shows the boot
splash's picture behind the login (`modules/gdm.nix`).

## Layout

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
| `modules/hyprland.nix` | Hyprland + the cykler-caelestia shell, with the bongo-cat patch |
| `modules/scripts.nix` | `gens`: pick old generations in fzf and delete them |
| `home/` | home-manager, one file per area, imported by `home/default.nix`: packages, dotfiles links, spotlight, runeterm, git |
| `home/dotfiles/` | real config files, linked out of the store: edit them in place, no rebuild needed |
| `home/dotfiles/hypr/` | Hyprland (above) |
| `home/dotfiles/caelestia/` | the shell's settings; its settings window writes here, so commit what it changes |
| `patches/caelestia-bongo.patch` | the bongo cat for Caelestia |

## Credits

[Caelestia](https://github.com/caelestia-dots/shell) by the caelestia-dots team, and
[cykler-caelestia](https://github.com/cykler01/cykler-caelestia), the fork this builds on (both
GPL-3.0); the bongo cat gif comes with Caelestia. The wallpaper in the screenshots isn't mine.

## Notes to myself

### Apply

```bash
rebuild        # = nixos-rebuild switch --flake ~/root_nix_files#lenovoLaptop --sudo
```

New files must be `git add`ed before a rebuild (flakes ignore untracked files).
Update: `nix flake update`, then `rebuild`. Roll back: pick an older generation in the boot menu.

One input is a local repo on this machine (`git+file:///home/adi/code/spotlight`). Elsewhere the
flake won't build until it points at its GitHub copy.

### Fonts

Fonts in nixpkgs go in `fonts.packages` (`modules/desktop.nix`). Font files of my own (several
are commercial, so they're not in this repo) live in `~/.fonts`, which `home/dotfiles.nix` links
to `~/.local/share/fonts` because NixOS's fontconfig doesn't read `~/.fonts`; after adding one,
`fc-cache -f`.

### Binaries in ~/.local/bin

Prebuilt binaries run through nix-ld. If one fails with a missing `.so`, add its package to
`programs.nix-ld.libraries` in `modules/python.nix`. A binary built in a `nix-shell` should be pointed
at the nix-ld loader so garbage collection can't break it:
`patchelf --set-interpreter /lib64/ld-linux-x86-64.so.2 --remove-rpath <binary>`.

runeterm: `cd ~/code/rune_ghostty && nix-shell -p cargo rustc pkg-config rustPlatform.bindgenHook libxkbcommon wayland`,
then `export PKG_CONFIG_PATH_x86_64_unknown_linux_gnu=$PWD/vendor/ghostty-vt/lib/pkgconfig:$PKG_CONFIG_PATH_x86_64_unknown_linux_gnu`
(the Nix pkg-config wrapper ignores plain `PKG_CONFIG_PATH`), `cargo build --release -p runeterm`, copy and patchelf as above.
