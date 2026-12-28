#!/bin/bash
# Generic Yes/No confirmation via rofi (config-short.rasi: message + 2 rows).
# Usage: confirm.sh "Question?"
# Exit 0 only if "Yes" is chosen; No, Escape, or empty input exit 1.
# Intended for chaining: confirm.sh "Shutdown?" && systemctl poweroff

message="${1:-Are you sure?}"

choice=$(printf 'Yes\nNo\n' | rofi -dmenu -i -mesg "$message" -config "$HOME/.config/rofi/config-short.rasi")

[ "$choice" = "Yes" ]
