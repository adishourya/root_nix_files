#!/bin/sh
# Speaker volume and mute, with a meter (osd.sh).   volume.sh up | down | mute
sink=@DEFAULT_AUDIO_SINK@
case "$1" in
    up)   wpctl set-mute "$sink" 0; wpctl set-volume -l 1 "$sink" 5%+ ;;
    down) wpctl set-volume "$sink" 5%- ;;
    mute) wpctl set-mute "$sink" toggle ;;
    *) echo "usage: $0 up|down|mute" >&2; exit 2 ;;
esac
# "Volume: 0.45" or "Volume: 0.45 [MUTED]"
set -- $(wpctl get-volume "$sink")
pct=$(awk "BEGIN { printf \"%d\", $2 * 100 + 0.5 }")
if [ "$3" = "[MUTED]" ]; then text=Muted; icon=audio-volume-muted; else text="$pct%"; icon=audio-volume-high; fi
exec "$(dirname "$0")/osd.sh" volume "$icon" "Volume" "$text" "$pct"
