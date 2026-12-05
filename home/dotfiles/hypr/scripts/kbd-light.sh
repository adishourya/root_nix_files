#!/bin/sh
# Laptop keyboard light off / back on, through logind (no root), with a popup.
# Off remembers the level it was at; on brings that back (or full if it was never set).
#   kbd-light.sh toggle | off | on
led=$(ls -d /sys/class/leds/*kbd_backlight* 2>/dev/null | head -1)
[ -n "$led" ] || exit 1
name=$(basename "$led")
cur=$(cat "$led/brightness")
max=$(cat "$led/max_brightness")
saved="${XDG_RUNTIME_DIR:-/tmp}/kbd-light"

case "$1" in
    toggle) [ "$cur" -gt 0 ] && want=off || want=on ;;
    on|off) want=$1 ;;
    *) echo "usage: $0 toggle|on|off" >&2; exit 2 ;;
esac

if [ "$want" = off ]; then
    [ "$cur" -gt 0 ] && echo "$cur" > "$saved"
    new=0
else
    new=$(cat "$saved" 2>/dev/null || echo "$max")
    [ "$new" -gt 0 ] 2>/dev/null || new=$max
fi

busctl call org.freedesktop.login1 /org/freedesktop/login1/session/auto \
    org.freedesktop.login1.Session SetBrightness ssu leds "$name" "$new"

pct=$(( new * 100 / max ))
[ "$new" -eq 0 ] && text=off || text="$pct%"
exec "$(dirname "$0")/osd.sh" kbd-light keyboard-brightness "Keyboard light" "$text" "$pct"
