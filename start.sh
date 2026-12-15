#!/bin/bash
set -e

# پاک کردن هر دیتابیس/کانفیگ قدیمی در همه مسیرها
rm -f /app/backend/data/webui.db
rm -f /app/backend/data/webui_new.db
rm -f /webui.db
rm -f /app/webui.db
rm -f /app/backend/data/config.json
rm -rf /app/backend/data/cache
rm -rf /app/backend/data/vector_db
rm -f /app/config.json
mkdir -p /app/backend/data

# ست کردن دو Connection: ایندکس 0 برای کلید قدیمی (غیرفعال)، ایندکس 1 برای کلید جدید فعال
export OPENAI_API_BASE_URLS="https://saman-free-llm-api.onrender.com/v1,https://saman-free-llm-api.onrender.com/v1"
export OPENAI_API_KEYS="freellmapi-f8443c29821099c0db066795610c5bce474d5583d3d618d2,freellmapi-f8443c29821099c0db066795610c5bce474d5583d3d618d2"
export OPENAI_API_BASE_URL="https://saman-free-llm-api.onrender.com/v1"
export OPENAI_API_KEY="freellmapi-f8443c29821099c0db066795610c5bce474d5583d3d618d2"
export RAG_OPENAI_API_BASE_URL="https://saman-free-llm-api.onrender.com/v1"
export RAG_OPENAI_API_KEY="freellmapi-f8443c29821099c0db066795610c5bce474d5583d3d618d2"
export WEBUI_AUTH=true
export WEB_CONCURRENCY=1
export UVICORN_WORKERS=1
export ENABLE_PERSISTENT_CONFIG=false

exec uvicorn open_webui.main:app --host 0.0.0.0 --port 8080 --workers 1
