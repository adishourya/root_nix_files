#!/usr/bin/env bash
# Laptop keyboard light off / back to its last level, through logind (no root needed).
# My Hyprland script, minus the on-screen popup. Usage: kbd-light.sh toggle|on|off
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
