#!/bin/sh
# Screenshots like niri's: saved to ~/Pictures/Screenshots and copied to the clipboard.
#   screenshot.sh region | screen
dir="$HOME/Pictures/Screenshots"
mkdir -p "$dir"
file="$dir/Screenshot from $(date '+%Y-%m-%d %H-%M-%S').png"

case "${1:-region}" in
    region) geom=$(slurp -d) || exit 0; grim -g "$geom" "$file" ;;
    screen) grim "$file" ;;
    *) echo "usage: $0 region|screen" >&2; exit 2 ;;
esac || exit 1

wl-copy --type image/png < "$file"
notify-send -a Screenshot -i "$file" "Screenshot saved" "$(basename "$file")" 2>/dev/null
