#!/usr/bin/env bash
URL="${1:-http://127.0.0.1:8080}"

code=$(curl -s -o /dev/null -w "%{http_code}" --max-time 5 "$URL")

[ "$code" = "000" ] && echo "No response (connection failed or timed out)"

if [ "$code" -ge 200 ] && [ "$code" -lt 400 ]; then
  echo "$URL is UP ($code)"
  exit 0
else
  echo "$URL is DOWN ($code)"
  exit 1
fi
