#!/bin/sh
# Microphone mute, with a notification (osd.sh).   mic.sh mute
src=@DEFAULT_AUDIO_SOURCE@
wpctl set-mute "$src" toggle
if wpctl get-volume "$src" | grep -q MUTED; then
    exec "$(dirname "$0")/osd.sh" mic microphone-sensitivity-muted "Microphone" "Muted"
else
    exec "$(dirname "$0")/osd.sh" mic microphone-sensitivity-high "Microphone" "On"
fi
