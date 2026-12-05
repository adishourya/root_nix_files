#!/usr/bin/env bash
# Screenshot to ~/Pictures/Screenshots, also copied to the clipboard (my Hyprland script, minus
# the window mode and the notification). Usage: screenshot.sh region|screen
dir="$HOME/Pictures/Screenshots"
mkdir -p "$dir"
file="$dir/Screenshot from $(date '+%Y-%m-%d %H-%M-%S').png"

case "${1:-region}" in
    region) geom=$(slurp -d) || exit 0; grim -g "$geom" "$file" ;;
    screen) grim "$file" ;;
    *) echo "usage: $0 region|screen" >&2; exit 2 ;;
esac || exit 1

wl-copy --type image/png < "$file"
