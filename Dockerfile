FROM ghcr.io/open-webui/open-webui:main

RUN apt-get update && apt-get install -y python3 python3-pip unzip curl && \
    pip3 install requests --break-system-packages && \
    curl -L https://github.com/rclone/rclone/releases/download/v1.76.0/rclone-v1.76.0-linux-amd64.zip -o /tmp/rclone.zip && \
    unzip /tmp/rclone.zip -d /tmp/ && \
    mv /tmp/rclone-v1.76.0-linux-amd64/rclone /usr/local/bin/ && \
    chmod +x /usr/local/bin/rclone && \
    rm -rf /tmp/rclone*

RUN pip3 uninstall -y \
    torch \
    torchvision \
    transformers \
    sentence-transformers \
    opencv-python \
    matplotlib \
    pytest \
    isort \
    scipy \
    pandas \
    || true

# black و pillow و chromadb و numpy رو نگه می‌داریم (چون Open WebUI بهشون نیاز داره)
RUN pip3 install pillow chromadb numpy black --break-system-packages || true

RUN rm -rf /root/.cache/pip && \
    find /app -name "*.pyc" -delete && \
    find /app -name "__pycache__" -type d -exec rm -rf {} + || true

COPY setup_openwebui.py /app/setup_openwebui.py

HEALTHCHECK --interval=30s --timeout=10s --start-period=300s --retries=10 \
  CMD curl -f http://localhost:8080/health || exit 1

# ست کردن کلیدها مستقیم در Dockerfile (مقادیر رو با کلیدهای واقعی خودت جایگزین کن)
CMD export WEBUI_SECRET_KEY="AESuMPgIA7bb6vfXSG0DgUt-ILR8yRqlkKRdHDq-R08=" && \
    export OAUTH_SESSION_TOKEN_ENCRYPTION_KEY="5oFLo7fFZ3KQ0jGvKxgoqOocARiNhxbQZkzLCNFj5U0=" && \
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
