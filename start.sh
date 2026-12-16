#!/bin/bash

# ========== تنظیمات ==========
DATA_DIR="/app/backend/data"
DB_FILE="$DATA_DIR/webui.db"
RCLONE_CONF="/root/.config/rclone/rclone.conf"

mkdir -p "$DATA_DIR" "$(dirname "$RCLONE_CONF")"

# ========== نوشتن کانفیگ rclone ==========
if [ -n "$RCLONE_CONFIG_CONTENT" ]; then
    echo "[sync] Writing rclone config..."
    printf '%s\n' "$RCLONE_CONFIG_CONTENT" > "$RCLONE_CONF"
    chmod 600 "$RCLONE_CONF"
    echo "[sync] Config written, first line: $(head -1 "$RCLONE_CONF")"
else
    echo "[sync] ERROR: RCLONE_CONFIG_CONTENT is empty!"
fi

# ========== تست اتصال rclone ==========
echo "[sync] rclone version:"
rclone version 2>&1 || true

echo "[sync] rclone remotes:"
rclone listremotes 2>&1 || true

echo "[sync] Testing Google Drive access:"
rclone lsd gdrive1: 2>&1 || echo "[sync] WARNING: Cannot access gdrive1"

# ========== دانلود دیتابیس از Drive ==========
echo "[sync] Downloading webui.db from Google Drive..."
if rclone copyto gdrive1:openwebui/webui.db "$DB_FILE" --checksum 2>&1; then
    echo "[sync] Download SUCCESS"
    ls -la "$DB_FILE" 2>&1 || true
else
    echo "[sync] No backup found or download failed (starting fresh)"
fi

# ========== حلقه آپلود دوره‌ای — هر ۲ دقیقه ==========
(
  while true; do
    sleep 120
    echo "[sync] Checking for changes... $(date -u +%Y-%m-%dT%H:%M:%SZ)"
    if [ -f "$DB_FILE" ]; then
      if command -v sqlite3 >/dev/null 2>&1; then
        sqlite3 "$DB_FILE" ".backup '/tmp/webui_backup.db'" 2>&1 && \
        rclone copyto /tmp/webui_backup.db gdrive1:openwebui/webui.db --checksum 2>&1 && \
        echo "[sync] Uploaded webui.db (snapshot)" || echo "[sync] Upload FAILED"
      else
        echo "[sync] sqlite3 NOT FOUND"
        rclone copyto "$DB_FILE" gdrive1:openwebui/webui.db --checksum 2>&1 && \
        echo "[sync] Uploaded webui.db" || echo "[sync] Upload FAILED"
      fi
    else
      echo "[sync] DB file not found at $DB_FILE"
    fi
  done
) &

# ========== متغیرهای Open WebUI ==========
export OPENAI_API_BASE_URL="https://saman-free-llm-api.onrender.com/v1"
export OPENAI_API_KEY="freellmapi-f0e6708739ebd69b97b4e29d0acfe23ebab7753cad86c082"
export OPENAI_API_BASE_URLS="https://saman-free-llm-api.onrender.com/v1"
export OPENAI_API_KEYS="freellmapi-f0e6708739ebd69b97b4e29d0acfe23ebab7753cad86c082"
export WEBUI_AUTH=true
export WEB_CONCURRENCY=1
export UVICORN_WORKERS=1
export ENABLE_PERSISTENT_CONFIG=false

# ========== کاهش مصرف حافظه ==========
export ENABLE_RAG=false
export ENABLE_RAG_WEB_SEARCH=false
export ENABLE_RAG_LOCAL_WEB_FETCH=false
export RAG_EMBEDDING_AUTO_UPDATE=false
export ENABLE_LOCAL_MODELS=false
export ENABLE_OLLAMA_API=false

# ========== اجرای Open WebUI ==========
echo "[start] Starting uvicorn..."
uvicorn open_webui.main:app --host 0.0.0.0 --port 8080 --workers 1 &
UV_PID=$!
wait $UV_PID
