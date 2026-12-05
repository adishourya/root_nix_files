#!/bin/sh
# Microphone mute.   mic.sh mute
# No popup of its own: Caelestia's on-screen display follows PipeWire.
wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle
