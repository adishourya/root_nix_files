# root_nix_files

My NixOS setup: **Hyprland** with **[bongobar](https://github.com/adishourya/bongobar)**, my own
bar, with bongo cats that type along with me and an orange cat that roams the desktop. One flake with home-manager, for a Legion Slim 5
16ARP9 (RTX 4070, dGPU only).

## The bar

bongobar (Rust) draws on the CPU, so it never loads the GPU driver. It idles at about 11 MB,
against about 500 MB for the Caelestia shell it replaced. It shows:

- workspaces on the left (numbers, or icons such as the NixOS logo, Pac-Man and ghosts);
- the time in the centre;
- on the right, the bongo cat with my typing speed in words per minute, Wi-Fi, battery and a
  notification bell.

It is also the notification server, with toasts and a history panel. More critters can float
over the windows and bang along on every key press.

Its settings are [`home/dotfiles/bongobar/config.toml`](home/dotfiles/bongobar/config.toml)
(`~/.config/bongobar`). The bar redraws the moment the file is saved: colours, font, sizes, what
sits on the left, centre and right, workspace icons, clock format and battery colours.

**How the cats see your keys:** Wayland doesn't give an app the keys typed into other windows,
so bongobar reads the keyboards directly. That needs your user in the **`input` group**, and it
means any program you run could read raw key events. bongobar only counts the presses and the
typing speed, never which key.

The rest of what a desktop shell does comes from small tools, none of them on the GPU except the
lock screen while it's up:

- hyprlock + hypridle: lock after 5 minutes, screen off after 6, lock before sleep;
- swaybg: the wallpaper;
- polkit-gnome: password prompts.

## Use it

### The Hyprland config

[`home/dotfiles/hypr/`](home/dotfiles/hypr) is a Lua config (Hyprland 0.57+) and works without
NixOS: copy it to `~/.config/hypr`.

| File | What |
|---|---|
| `hyprland.lua` | Hyprland's default config with my monitors and env, starting bongobar, the wallpaper, the polkit agent and spotlight |
| `look.lua` | Caelestia's look (from [caelestia-dots](https://github.com/caelestia-dots/caelestia)): thin accent border, gaps, rounding, blur, animations, coloured from `colours.lua` |
| `hyprlock.conf`, `hypridle.conf` | the lock screen, and when to lock and blank the screen |
| `binds.lua` | my keys (below) |
| `rules.lua` | window rules; workspaces 1–5 on an external monitor and 6–10 on the laptop, rearranged when monitors come and go |
| `lid.lua` | docked: closing the lid turns the laptop panel off (its workspaces move over) instead of sleeping |
| `solo.lua` | no border on a lone window while the laptop has no external monitor |
| `cursor.lua` | the cat paw cursors (`home/dotfiles/cat-paw`, SVGs drawn by its `make.py`): theme, size, and two toes up while the right button is down |
| `scripts/` | volume, mic, brightness, keyboard light and screenshots; each change shows a notification with a meter (`osd.sh`) |

Things you'll want to change: the monitor in `hyprland.lua` (`eDP-1`, 2560x1600), the terminal
in `binds.lua` (`runeterm`, my own), and the launcher keys, which use
[spotlight](https://github.com/adishourya/spotlight), my launcher.

The bar uses Martian Grotesk, which isn't included: install it or set another `font` in
bongobar's config.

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
| N / Shift+N | notifications / do not disturb | Ctrl+H J K L | focus monitor |
| B | keyboard light | 1–0 / Shift+1–0 | workspace / move to it |
| Escape | lock | scroll | next / previous workspace |
| Shift+E | quit Hyprland | | |

Print takes a region screenshot (Ctrl+Print the whole screen), and the media, volume and
brightness keys work.

### The whole NixOS config

It's made for this one laptop, so read before you copy:

- `hosts/lenovoLaptop/` is this machine's hardware, user (`adi`) and locale.
- `modules/nvidia.nix` is an RTX 4070 in discrete-only mode, with its suspend fixes.
- The `spotlight` and `bongobar` inputs point at local checkouts (`git+file:///home/adi/code/…`):
  point them at your own copies (`flake = false`)
  or the flake won't build.

Then `nixos-rebuild switch --flake .#<your host>`. Sessions come from GDM, which shows the boot
splash's picture behind the login (`modules/gdm.nix`).

## Layout

| Path | What |
|---|---|
| `flake.nix` | inputs (nixpkgs 26.11, home-manager, my repos spotlight and bongobar, loaf, pdfterm); every module gets them as `inputs` |
| `hosts/lenovoLaptop/` | what's particular to this machine: hostname, locale, user, the generated hardware config |
| `modules/` | NixOS, one file per area, all listed in `modules/default.nix` |
| `modules/nix.nix` | flakes, unfree, store optimisation, weekly GC |
| `modules/boot/` | Limine menu (the workation picture, Martian Mono as a bitmap font) and Plymouth splash (the workation video on a loop), quiet boot; sources in `assets/workation/` |
| `modules/nvidia.nix` | open driver, suspend/resume services, S0ix |
| `modules/python.nix` | nix-ld libraries (uv Pythons, torch CUDA wheels, `~/.local/bin` binaries), CUDA cache |
| `modules/system.nix` | zsh, zram, lid, fstrim, gpg agent, Vial/QMK udev, qemu |
| `modules/network.nix` | NetworkManager with wpa_supplicant (for eduroam) |
| `modules/desktop.nix` | audio, Bluetooth, power profiles, printing, keyring, file portals, flatpak, fonts |
| `modules/gdm.nix` | GDM login screen with the workation picture |
| `modules/hyprland.nix` | Hyprland, hyprlock/hypridle, swaybg, polkit-gnome, the NVIDIA wake fix |
| `modules/scripts.nix` | `gens`: pick old generations in fzf and delete them |
| `home/` | home-manager, one file per area, imported by `home/default.nix`: packages, dotfiles links, spotlight, bongobar, runeterm, git |
| `home/dotfiles/` | real config files, linked out of the store: edit them in place, no rebuild needed |
| `home/dotfiles/hypr/` | Hyprland (above) |
| `home/dotfiles/bongobar/` | the bar's settings |

## Credits

The window look (`look.lua`) and the bar's grey scheme come from
[Caelestia](https://github.com/caelestia-dots/shell) by the caelestia-dots team, which this setup
used until 2026-12-09.

## Notes to myself

### Apply

```bash
rebuild        # = nixos-rebuild switch --flake ~/root_nix_files#lenovoLaptop --sudo
```

New files must be `git add`ed before a rebuild (flakes ignore untracked files).
Update: `nix flake update`, then `rebuild`. Roll back: pick an older generation in the boot menu.

Two inputs are local repos on this machine (`git+file:///home/adi/code/spotlight` and
`…/bongobar`): commit there, then `nix flake update <name>` here. Elsewhere the flake won't build
until they point at their GitHub copies.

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
