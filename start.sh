#!/bin/bash
set -e

rm -f /app/backend/data/webui.db
rm -f /app/backend/data/webui_new.db
rm -f /webui.db
rm -f /app/webui.db
rm -f /app/backend/data/config.json
rm -rf /app/backend/data/cache
rm -rf /app/backend/data/vector_db
rm -f /app/config.json
mkdir -p /app/backend/data

export OPENAI_API_BASE_URL="https://saman-free-llm-api.onrender.com/v1"
export OPENAI_API_KEY="freellmapi-b93e2668f040c8d8b3601ca78e86b7e28f7692155ae5988b"
export OPENAI_API_BASE_URLS="https://saman-free-llm-api.onrender.com/v1,https://saman-free-llm-api.onrender.com/v1"
export OPENAI_API_KEYS="freellmapi-b93e2668f040c8d8b3601ca78e86b7e28f7692155ae5988b,freellmapi-b93e2668f040c8d8b3601ca78e86b7e28f7692155ae5988b"
export RAG_OPENAI_API_BASE_URL="https://saman-free-llm-api.onrender.com/v1"
export RAG_OPENAI_API_KEY="freellmapi-b93e2668f040c8d8b3601ca78e86b7e28f7692155ae5988b"
export WEBUI_AUTH=true
export WEB_CONCURRENCY=1
export UVICORN_WORKERS=1
export ENABLE_PERSISTENT_CONFIG=false

exec uvicorn open_webui.main:app --host 0.0.0.0 --port 8080 --workers 1
