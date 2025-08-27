#!/usr/bin/env bash
set -euo pipefail
SCRIPTS_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPTS_DIR/config.sh"

subject="$1"
body="$2"

case "$ALERT_METHOD" in
  console)
    echo "===== ALERT ====="
    echo "$subject"
    echo ""
    echo "$body"
    echo "===== END ALERT ====="
    ;;
  mail)
    if command -v mail >/dev/null 2>&1; then
      printf "%s\n\n%s\n" "$subject" "$body" | mail -s "$subject" "$EMAIL_TO"
    else
      echo "mail command not found; saving to $REPORT_DIR/alerts.log"
      echo "[$(date)] $subject" >> "$REPORT_DIR/alerts.log"
      echo "$body" >> "$REPORT_DIR/alerts.log"
    fi
    ;;
  file)
    echo "[$(date)] $subject" >> "$REPORT_DIR/alerts.log"
    echo "$body" >> "$REPORT_DIR/alerts.log"
    ;;
  *)
    echo "Unknown ALERT_METHOD $ALERT_METHOD, printing to console"
    echo "$subject"
    echo "$body"
    ;;
esac
