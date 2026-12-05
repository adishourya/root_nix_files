#!/bin/sh
# Speaker volume and mute.   volume.sh up | down | mute
# No popup of its own: Caelestia's on-screen slider follows PipeWire.
sink=@DEFAULT_AUDIO_SINK@
case "$1" in
    up)   wpctl set-mute "$sink" 0; wpctl set-volume -l 1 "$sink" 5%+ ;;
    down) wpctl set-volume "$sink" 5%- ;;
    mute) wpctl set-mute "$sink" toggle ;;
    *) echo "usage: $0 up|down|mute" >&2; exit 2 ;;
esac
