#!/bin/sh
v=$(pactl get-sink-volume @DEFAULT_SINK@ 2>/dev/null | grep -o '[0-9]*%' | head -1 | tr -d '%')
m=$(pactl get-sink-mute @DEFAULT_SINK@ 2>/dev/null | awk '{print $2}')
echo "{\"volume\": ${v:-0}, \"muted\": \"${m:-no}\"}"
