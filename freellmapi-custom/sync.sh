#!/bin/bash
set -e

mkdir -p /app/data ~/.config/rclone
if [ -n "$RCLONE_CONFIG_CONTENT" ]; then
  echo "$RCLONE_CONFIG_CONTENT" > ~/.config/rclone/rclone.conf
fi

echo "[sync] Downloading freeapi.db from Google Drive..."
rclone copy gdrive1:freellmapi/freeapi.db /app/data/ 2>/dev/null || echo "[sync] No backup found."

(
  while true; do
    sleep 120
    if [ -f /app/data/freeapi.db ]; then
      rclone copy /app/data/freeapi.db gdrive1:freellmapi/ 2>/dev/null && echo "[sync] Uploaded."
    fi
  done
) &

echo "[sync] Starting FreeLLMAPI..."
cd /app || cd /usr/src/app || cd /
if [ -f package.json ]; then
  exec npm start
else
  echo "[sync] package.json not found in /app, listing dir:"
  ls -la
  # اجرای دستور پیش‌فرض ایمیج
  exec /bin/sh -c "npm start" || exec node server.js || exec node dist/index.js || sleep 3600
fi
