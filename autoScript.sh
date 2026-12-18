#!/bin/sh

COUNT_FILE="$HOME/temp/.mv_count"

count=$(cat "$COUNT_FILE" 2>/dev/null || echo 0)
count=$((count + 1))

echo "$count" > "$COUNT_FILE"

mv ~/screenshots/screenshot.png ~/temp/scrot$count.png
