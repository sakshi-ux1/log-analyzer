#!/usr/bin/env bash
# Configuration for Log Analyzer

# Log directory
LOG_DIR="$HOME/log-analyzer/logs"

# Reports & state
REPORT_DIR="$HOME/log-analyzer/reports"
STATE_DIR="$HOME/log-analyzer/state"

# Alert method: console | mail | file
ALERT_METHOD="mail"

# Alert threshold: new hits required to trigger alert
ALERT_THRESHOLD=5

# If using mail (make sure `mailutils` is installed)
EMAIL_TO="your-email@example.com"

# Patterns to search (regex, case-insensitive)
PATTERNS=("ERROR" "CRITICAL" "WARNING" "Exception" " 500 ")

# Scripts directory (auto-detect)
SCRIPTS_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
