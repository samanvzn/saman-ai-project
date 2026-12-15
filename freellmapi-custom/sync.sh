#!/bin/bash
set -e

mkdir -p /app/data ~/.config/rclone
if [ -n "$RCLONE_CONFIG_CONTENT" ]; then
  echo "$RCLONE_CONFIG_CONTENT" > ~/.config/rclone/rclone.conf
fi

echo "[sync] Downloading freeapi.db from Google Drive..."
rclone copy gdrive1:freellmapi/freeapi.db /app/data/ 2>/dev/null || echo "[sync] No backup found."

upload_loop() {
  while true; do
    sleep 120
    if [ -f /app/data/freeapi.db ]; then
      rclone copy /app/data/freeapi.db gdrive1:freellmapi/ 2>/dev/null && echo "[sync] Uploaded."
    fi
  done
}
upload_loop &

echo "[sync] Starting FreeLLMAPI..."
exec npm start
