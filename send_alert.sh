#!/bin/bash

LOG_FILE="/var/log/syslog"   # change if you want a different log
LAST_POS_FILE="$HOME/log-analyzer/.lastpos"
TMP_FILE="$HOME/log-analyzer/.tmp_errors"
EMAIL="sakshi72960@gmail.com"

# If no last position file, start from 1
if [[ ! -f "$LAST_POS_FILE" ]]; then
    echo 1 > "$LAST_POS_FILE"
fi

LAST_POS=$(cat "$LAST_POS_FILE")
TOTAL_LINES=$(wc -l < "$LOG_FILE")

# Extract only new lines since last check
if [[ $TOTAL_LINES -ge $LAST_POS ]]; then
    sed -n "$LAST_POS,$TOTAL_LINES p" "$LOG_FILE" > "$TMP_FILE"
fi

# Update the last position
echo $((TOTAL_LINES+1)) > "$LAST_POS_FILE"

# Search for errors
if grep -i "error" "$TMP_FILE" > /dev/null; then
    echo "[ALERT] Errors detected in logs:" | tee -a "$HOME/log-analyzer/cron.log"
    cat "$TMP_FILE" | grep -i "error" | tee -a "$HOME/log-analyzer/cron.log" \
    | mail -aFrom:alert@log-analyzer -s "🚨 Log Analyzer Alert: Errors Found" "$EMAIL"
    echo "[INFO] Alert sent to $EMAIL" | tee -a "$HOME/log-analyzer/cron.log"
else
    echo "[INFO] No new errors detected at $(date)" >> "$HOME/log-analyzer/cron.log"
fi

