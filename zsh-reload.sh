#!/bin/sh
for f in ~/.cache/zsh-pids/*; do
  pid=${f##*/}
  kill -USR1 "$pid" 2>/dev/null || rm -f "$f"   # clean up dead entries
done
