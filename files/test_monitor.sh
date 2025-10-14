#!/usr/bin/env bash

set -o nounset

LOG_FILE="/var/log/monitoring.log"
PID_FILE="/var/run/test_monitor.pid"
PROCESS_NAME="sleep"
MONITOR_URL="https://test.com/monitoring/test/api"
CURL_OPTS="-fsS --max-time 5"

if ! command -v curl >/dev/null 2>&1; then
  echo "$(date '+%Y-%m-%d %H:%M:%S') — ERROR: curl not found" >> "$LOG_FILE" 2>/dev/null || true
  exit 2
fi

if ! touch "$LOG_FILE" >/dev/null 2>&1; then
  echo "Cannot write to $LOG_FILE. Run the script as root or fix permissions." >&2
  exit 2
fi

PID=$(pgrep -x "$PROCESS_NAME" || true)


if [ -z "$PID" ]; then
  exit 0
fi

OLD_PID=""
if [ -f "$PID_FILE" ]; then
  OLD_PID=$(cat "$PID_FILE" 2>/dev/null || true)
fi

if [ -n "$OLD_PID" ] && [ "$PID" != "$OLD_PID" ]; then
  echo "$(date '+%Y-%m-%d %H:%M:%S') — Процесс test  перезапущен (PID: $PID, старый PID: $OLD_PID)" >> "$LOG_FILE"
fi

echo "$PID" > "$PID_FILE"

if ! curl $CURL_OPTS -o /dev/null "$MONITOR_URL"; then
  echo "$(date '+%Y-%m-%d %H:%M:%S') — Сервер мониторинга недоступен: $MONITOR_URL" >> "$LOG_FILE"
  exit 1
fi

exit 0
