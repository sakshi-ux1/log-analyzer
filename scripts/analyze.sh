#!/usr/bin/env bash
set -euo pipefail
SCRIPTS_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPTS_DIR/config.sh"

mkdir -p "$REPORT_DIR" "$STATE_DIR"

timestamp="$(date '+%Y-%m-%d %H:%M:%S')"
report_file="$REPORT_DIR/report-$(date '+%Y%m%d-%H%M%S').txt"
tmp_state="$STATE_DIR/last_counts.tmp"
prev_state="$STATE_DIR/last_counts.txt"

echo "Log Analyzer Report" > "$report_file"
echo "Generated: $timestamp" >> "$report_file"
echo "" >> "$report_file"

declare -A prevcounts
if [[ -f "$prev_state" ]]; then
  while IFS='=' read -r key val; do
    prevcounts["$key"]="$val"
  done < "$prev_state"
fi

total_new=0
declare -A currcounts

for pattern in "${PATTERNS[@]}"; do
  count=0
  shopt -s nullglob
  for f in "$LOG_DIR"/*.log; do
    n=$(grep -E -i "$pattern" "$f" 2>/dev/null | wc -l || true)
    count=$((count + n))
  done
  shopt -u nullglob

  currcounts["$pattern"]="$count"
  prev=${prevcounts["$pattern"]:-0}
  delta=$((count - prev))
  if (( delta < 0 )); then delta=$count; fi

  echo "$pattern: $count (Δ $delta)" >> "$report_file"
  echo "$pattern=$count" >> "$tmp_state"
  total_new=$((total_new + delta))
done

echo "" >> "$report_file"
echo "Total NEW hits: $total_new" >> "$report_file"

mv "$tmp_state" "$prev_state"

if (( total_new >= ALERT_THRESHOLD )); then
  subject="ALERT: $total_new new log issues"
  body="$(cat "$report_file")"
  "$SCRIPTS_DIR/send_alert.sh" "$subject" "$body"
fi

echo "Report saved: $report_file"
