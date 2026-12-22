#!/bin/sh
# Redraws the cat paw cursors into themes/ after a change to make.py, and shows them at once.
cd "$(dirname "$(readlink -f "$0")")" || exit 1
nix shell nixpkgs#hyprcursor nixpkgs#xcursorgen nixpkgs#librsvg nixpkgs#python3 -c python3 make.py || exit 1
hyprctl setcursor cat-paw "${HYPRCURSOR_SIZE:-48}"
