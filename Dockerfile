FROM ghcr.io/open-webui/open-webui:main

RUN apt-get update && apt-get install -y python3 python3-pip unzip curl && \
    pip3 install requests --break-system-packages && \
    curl -L https://github.com/rclone/rclone/releases/download/v1.76.0/rclone-v1.76.0-linux-amd64.zip -o /tmp/rclone.zip && \
    unzip /tmp/rclone.zip -d /tmp/ && \
    mv /tmp/rclone-v1.76.0-linux-amd64/rclone /usr/local/bin/ && \
    chmod +x /usr/local/bin/rclone && \
    rm -rf /tmp/rclone*

COPY setup_openwebui.py /app/setup_openwebui.py

# Health check
HEALTHCHECK --interval=30s --timeout=10s --start-period=180s --retries=5 \
  CMD curl -f http://localhost:8080/health || exit 1

# اجرای setup در پس‌زمینه + شروع Open WebUI با uvicorn مستقیم
CMD (sleep 60 && python3 /app/setup_openwebui.py &) && \
    export WEBUI_SECRET_KEY=${WEBUI_SECRET_KEY:-saman-super-secret-key-2026-change-me-please} && \
    export RAG_EMBEDDING_ENGINE=openai && \
    export RAG_EMBEDDING_MODEL=text-embedding-3-small && \
    export RAG_OPENAI_API_BASE_URL=${OPENAI_API_BASE_URL} && \
    export RAG_OPENAI_API_KEY=${OPENAI_API_KEY} && \
    export ENABLE_RAG_WEB_SEARCH=false && \
    export ENABLE_RAG_LOCAL_WEB_FETCH=false && \
    export RAG_EMBEDDING_AUTO_UPDATE=false && \
    uvicorn open_webui.main:app --host 0.0.0.0 --port 8080
