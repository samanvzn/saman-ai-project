FROM ghcr.io/open-webui/open-webui:main

# ۱. نصب ابزارهای ضروری
RUN apt-get update && apt-get install -y python3 python3-pip unzip curl && \
    pip3 install requests --break-system-packages && \
    curl -L https://github.com/rclone/rclone/releases/download/v1.76.0/rclone-v1.76.0-linux-amd64.zip -o /tmp/rclone.zip && \
    unzip /tmp/rclone.zip -d /tmp/ && \
    mv /tmp/rclone-v1.76.0-linux-amd64/rclone /usr/local/bin/ && \
    chmod +x /usr/local/bin/rclone && \
    rm -rf /tmp/rclone*

# ۲. لاغر کردن Open WebUI
RUN pip3 uninstall -y \
    torch \
    torchvision \
    transformers \
    opencv-python \
    matplotlib \
    pytest \
    black \
    isort \
    || true

RUN pip3 install pillow chromadb sentence-transformers --break-system-packages || true

# ۳. پاک کردن کش‌ها
RUN rm -rf /root/.cache/pip && \
    find /app -name "*.pyc" -delete && \
    find /app -name "__pycache__" -type d -exec rm -rf {} + || true

# ۴. ساخت Swap 512MB برای جلوگیری از OOM
RUN fallocate -l 512M /swapfile && \
    chmod 600 /swapfile && \
    mkswap /swapfile && \
    swapon /swapfile || true

# ۵. کپی کردن اسکریپت (فعلاً اجرا نمیشه)
COPY setup_openwebui.py /app/setup_openwebui.py

# ۶. Health check با زمان انتظار بیشتر
HEALTHCHECK --interval=30s --timeout=10s --start-period=300s --retries=10 \
  CMD curl -f http://localhost:8080/health || exit 1

# ۷. اجرای uvicorn با تنظیمات بهینه
CMD export WEBUI_SECRET_KEY=${WEBUI_SECRET_KEY:-saman-super-secret-key-2026-change-me-please} && \
    export RAG_EMBEDDING_ENGINE=openai && \
    export RAG_EMBEDDING_MODEL=text-embedding-3-small && \
    export RAG_OPENAI_API_BASE_URL=${OPENAI_API_BASE_URL} && \
    export RAG_OPENAI_API_KEY=${OPENAI_API_KEY} && \
    export ENABLE_RAG_WEB_SEARCH=false && \
    export ENABLE_RAG_LOCAL_WEB_FETCH=false && \
    export RAG_EMBEDDING_AUTO_UPDATE=false && \
    export ENABLE_LOCAL_MODELS=false && \
    export ENABLE_OLLAMA_API=false && \
    export VECTOR_DB=chroma && \
    export WEBUI_AUTH=false && \
    export WEB_CONCURRENCY=1 && \
    export UVICORN_WORKERS=1 && \
    uvicorn open_webui.main:app --host 0.0.0.0 --port 8080 --workers 1 --limit-concurrency 1
