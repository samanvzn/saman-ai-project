#!/bin/bash
set -e -x

# پاک کردن دیتابیس‌های قدیمی محلی
rm -f /app/backend/data/webui.db
rm -f /app/backend/data/webui_new.db
rm -f /webui.db /app/webui.db
mkdir -p /app/backend/data ~/.config/rclone

# تنظیم rclone
if [ -n "$RCLONE_CONFIG_CONTENT" ]; then
  echo "$RCLONE_CONFIG_CONTENT" > ~/.config/rclone/rclone.conf
fi

# دانلود دیتابیس از گوگل درایو (اگر وجود داشته باشد)
echo "[sync] Listing /app/backend/data:" >&2 && ls -la /app/backend/data >&2 2>&1 || true && echo "[sync] Downloading webui.db from Google Drive..."
rclone copy gdrive1:openwebui/webui.db /app/backend/data/ 2>/dev/null || echo "[sync] No backup found."

# حلقه آپلود دوره‌ای
(
  while true; do
    sleep 120
    if [ -f /app/backend/data/webui.db ]; then
      mkdir -p /tmp/rclone_test && rclone copy /app/backend/data/webui.db gdrive1:openwebui/ --ignore-times && echo "[sync] Uploaded webui.db" || echo "[sync] Upload FAILED"
    fi
  done
) &

export OPENAI_API_BASE_URL="https://saman-free-llm-api.onrender.com/v1"
export OPENAI_API_KEY="freellmapi-f0e6708739ebd69b97b4e29d0acfe23ebab7753cad86c082"
export OPENAI_API_BASE_URLS="https://saman-free-llm-api.onrender.com/v1"
export OPENAI_API_KEYS="freellmapi-f0e6708739ebd69b97b4e29d0acfe23ebab7753cad86c082"
export RAG_OPENAI_API_BASE_URL="https://saman-free-llm-api.onrender.com/v1"
export RAG_OPENAI_API_KEY="freellmapi-f0e6708739ebd69b97b4e29d0acfe23ebab7753cad86c082"
export WEBUI_AUTH=true
export WEB_CONCURRENCY=1
export UVICORN_WORKERS=1
export ENABLE_PERSISTENT_CONFIG=false

exec uvicorn open_webui.main:app --host 0.0.0.0 --port 8080 --workers 1
