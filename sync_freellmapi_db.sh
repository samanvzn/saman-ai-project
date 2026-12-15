#!/bin/bash
set -e

# مسیر فایل دیتابیس FreeLLMAPI
DB_PATH="/app/data/freeapi.db"
DB_DIR=$(dirname "$DB_PATH")

mkdir -p "$DB_DIR"

# تنظیم rclone از متغیر محیطی
if [ -n "$RCLONE_CONFIG_CONTENT" ]; then
  mkdir -p ~/.config/rclone
  echo "$RCLONE_CONFIG_CONTENT" > ~/.config/rclone/rclone.conf
fi

# دانلود دیتابیس از گوگل درایو (اگر وجود داشته باشد)
echo "[sync] Downloading freeapi.db from Google Drive..."
rclone copy gdrive1:freellmapi/freeapi.db "$DB_DIR/" 2>/dev/null || echo "[sync] No backup found, starting fresh."

# تابع آپلود دوره‌ای
upload_loop() {
  while true; do
    sleep 120
    if [ -f "$DB_PATH" ]; then
      rclone copy "$DB_PATH" gdrive1:freellmapi/ 2>/dev/null && echo "[sync] Uploaded freeapi.db"
    fi
  done
}

# شروع آپلود پس‌زمینه
upload_loop &

# اجرای FreeLLMAPI
echo "[sync] Starting FreeLLMAPI..."
exec npm start
