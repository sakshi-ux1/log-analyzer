#!/usr/bin/env bash
set -euo pipefail
LOG_DIR="$HOME/log-analyzer/logs"
mkdir -p "$LOG_DIR"

for i in 1 2 3; do
  logfile="$LOG_DIR/app-$i.log"
  for j in $(seq 1 50); do
    t="$(date '+%Y-%m-%d %H:%M:%S')"
    r=$((RANDOM % 100))
    if (( r < 5 )); then
      echo "$t ERROR: Something bad happened request=$j" >> "$logfile"
    elif (( r < 10 )); then
      echo "$t CRITICAL: Panic occurred request=$j" >> "$logfile"
    elif (( r < 20 )); then
      echo "$t WARNING: Possible issue request=$j" >> "$logfile"
    else
      echo "$t INFO: Normal operation request=$j" >> "$logfile"
    fi
  done
done
echo "Sample logs created in $LOG_DIR"

