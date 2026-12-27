#!/usr/bin/env bash
set -euo pipefail

command -v clock-rs >/dev/null 2>&1 || { echo "Error: clock-rs not found" >&2; exit 1; }
command -v jq       >/dev/null 2>&1 || { echo "Error: jq not found" >&2; exit 1; }
command -v kitty    >/dev/null 2>&1 || { echo "Error: kitty not found" >&2; exit 1; }
command -v niri     >/dev/null 2>&1 || { echo "Error: niri not found" >&2; exit 1; }

app_id='floating_clock'

window_id=$(niri msg --json windows | jq -r --arg app_id "$app_id" \
    '[.[] | select(.app_id == $app_id) | .id] | first // empty')

if [[ -n "$window_id" ]]; then
    echo "killing ${window_id}"
    niri msg action close-window --id "$window_id"
else
    echo "creating ${window_id}"
    kitty --override=confirm_os_window_close=0 --app-id "floating_clock" sh -c 'clock-rs -s' & disown
fi

