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
if rclone copy gdrive1:openwebui/webui.db "$DATA_DIR/" 2>&1; then
    echo "[sync] Download SUCCESS"
    ls -la "$DB_FILE" 2>&1 || true
else
    echo "[sync] No backup found or download failed (starting fresh)"
fi

# ========== حلقه آپلود دوره‌ای — هر ۱۰ دقیقه (کاهش مصرف) ==========
(
  while true; do
    sleep 600
    if [ -f "$DB_FILE" ]; then
      if command -v sqlite3 >/dev/null 2>&1; then
        sqlite3 "$DB_FILE" ".backup '/tmp/webui_backup.db'" 2>&1 && \
        rclone copy /tmp/webui_backup.db gdrive1:openwebui/ --checksum 2>&1 && \
        echo "[sync] Uploaded webui.db (snapshot)" || echo "[sync] Upload FAILED"
      else
        rclone copy "$DB_FILE" gdrive1:openwebui/ --checksum 2>&1 && \
        echo "[sync] Uploaded webui.db" || echo "[sync] Upload FAILED"
      fi
    fi
  done
) &

# ========== متغیرهای Open WebUI — کاهش شدید حافظه ==========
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

# ========== کاهش شدید حافظه ==========
export VECTOR_DB="none"
export ENABLE_RAG_WEB_SEARCH=false
export ENABLE_RAG_LOCAL_WEB_FETCH=false
export RAG_EMBEDDING_AUTO_UPDATE=false
export ENABLE_LOCAL_MODELS=false
export ENABLE_OLLAMA_API=false
export RAG_EMBEDDING_ENGINE=""
export RAG_EMBEDDING_MODEL=""
export RAG_OPENAI_API_KEY=""
export RAG_OPENAI_API_BASE_URL=""
export ENABLE_RAG=false
export ENABLE_IMAGE_GENERATION=false
export ENABLE_CODE_EXECUTION=false
export ENABLE_COMMUNITY_SHARING=false
export ENABLE_MESSAGE_RATING=false
export ENABLE_ADMIN_CHAT_ACCESS=false
export ENABLE_ADMIN_EXPORT=false
export ENABLE_SIGNUP=false
export ENABLE_LOGIN_FORM=false
export ENABLE_OAUTH_SIGNUP=false
export ENABLE_LDAP=false
export ENABLE_WEBSOCKET_SUPPORT=false
export ENABLE_API_KEY=false
export ENABLE_USER_WEBHOOKS=false
export ENABLE_CHANNELS=false
export ENABLE_FOLDERS=false
export ENABLE_NOTES=false
export ENABLE_AUTOMATIONS=false
export ENABLE_EVALUATION_ARENA_MODELS=false
export ENABLE_TAGS_GENERATION=false
export ENABLE_TITLE_GENERATION=false
export ENABLE_FOLLOW_UP_GENERATION=false
export ENABLE_SEARCH_QUERY_GENERATION=false
export ENABLE_AUTOCOMPLETE_GENERATION=false
export ENABLE_RETRIEVAL_QUERY_GENERATION=false
export ENABLE_TOPIC_DETECTION=false
export ENABLE_TAGS_GENERATION=false

# ========== اجرای Open WebUI ==========
exec uvicorn open_webui.main:app --host 0.0.0.0 --port 8080 --workers 1
