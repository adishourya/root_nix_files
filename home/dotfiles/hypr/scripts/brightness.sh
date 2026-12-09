#!/bin/sh
# Screen backlight, through logind with brightnessctl, with a meter (osd.sh).
#   brightness.sh up | down
case "$1" in
    up)   brightnessctl -q set +5% ;;
    down) brightnessctl -q set 5%- ;;
    *) echo "usage: $0 up|down" >&2; exit 2 ;;
esac
# -m: "device,class,current,percent%,max"
pct=$(brightnessctl -m | cut -d, -f4 | tr -d %)
exec "$(dirname "$0")/osd.sh" brightness display-brightness "Brightness" "$pct%" "$pct"
