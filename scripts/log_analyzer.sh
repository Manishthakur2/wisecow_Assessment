#!/usr/bin/env bash
LOG="${1:-scripts/sample_access.log}"

[ -f "$LOG" ] || { echo "Log file not found: $LOG"; exit 1; }

echo "=== Log Report: $LOG ==="

echo "Total requests:"
wc -l < "$LOG"

echo "404 errors:"
grep -c '" 404 ' "$LOG"

echo "Top 3 requested pages:"
awk '{print $7}' "$LOG" | sort | uniq -c | sort -rn | head -3

echo "Top 3 IP addresses:"
awk '{print $1}' "$LOG" | sort | uniq -c | sort -rn | head -3
