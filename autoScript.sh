#!/bin/bash
# Toggle eDP-1 scale between 1.5 and 1.0 in the themeux Hyprland template,
# then re-apply the active theme and reload Hyprland.
set -euo pipefail

TEMPLATE="$HOME/.config/themeux/userHome/.config/hypr/hyprland.lua"

# Current scale inside the eDP-1 monitor block
current=$(awk '/output *= *"eDP-1"/{f=1} f&&/scale/{gsub(/[^0-9.]/,"",$3); print $3; exit}' "$TEMPLATE")

if [ "$current" = "1.5" ]; then new="1.0"; else new="1.5"; fi

# Replace the scale line only within the eDP-1 block (up to its closing "})")
sed -i "/output *= *\"eDP-1\"/,/^})/ s/\(scale *= *\)[0-9.]*/\1$new/" "$TEMPLATE"

# Keybinds inherit Hyprland's PATH, which lacks ~/.local/bin
export PATH="$HOME/.local/bin:$PATH"
LOG="$HOME/.cache/themeux/autoScript.log"
mkdir -p "$(dirname "$LOG")"

if ! "$HOME/.local/bin/themeux" apply "$(cat "$HOME/.local/state/themeux/active_theme")" >"$LOG" 2>&1; then
    notify-send -u critical "eDP-1 scale" "themeux apply failed, see $LOG" 2>/dev/null || true
    exit 1
fi
hyprctl reload >/dev/null

notify-send -t 1500 "eDP-1 scale" "$current → $new" 2>/dev/null || true
