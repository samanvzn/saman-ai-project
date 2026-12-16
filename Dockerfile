FROM ghcr.io/open-webui/open-webui:0.14.0

# نصب ابزارهای لازم
RUN apt-get update && apt-get install -y --no-install-recommends \
    python3 \
    python3-pip \
    unzip \
    curl \
    sqlite3 \
    ca-certificates && \
    rm -rf /var/lib/apt/lists/*

# نصب rclone
RUN curl -fsSL https://github.com/rclone/rclone/releases/download/v1.76.0/rclone-v1.76.0-linux-amd64.zip -o /tmp/rclone.zip && \
    unzip -q /tmp/rclone.zip -d /tmp && \
    mv /tmp/rclone-v1.76.0-linux-amd64/rclone /usr/local/bin/rclone && \
    chmod +x /usr/local/bin/rclone && \
    rm -rf /tmp/rclone*

# حذف پکیج‌های سنگین (فقط torch و transformers و مدل‌های محلی)
RUN pip3 uninstall -y \
    torch \
    torchvision \
    torchaudio \
    transformers \
    sentence-transformers \
    opencv-python \
    opencv-python-headless \
    matplotlib \
    scipy \
    pandas \
    pytest \
    isort \
    onnxruntime \
    tokenizers \
    huggingface-hub \
    safetensors \
    accelerate \
    || true

# نصب مجدد پکیج‌های ضروری Open WebUI (که به اشتباه حذف شده بودند)
RUN pip3 install black --break-system-packages || true
RUN pip3 install chromadb --break-system-packages || true

# پاکسازی کش
RUN rm -rf /root/.cache/pip && \
    rm -rf /root/.cache/huggingface && \
    rm -rf /root/.cache/torch && \
    rm -rf /root/.cache/sentence-transformers && \
    find /app -name "*.pyc" -delete && \
    find /app -name "__pycache__" -type d -exec rm -rf {} + || true

# حذف فایل‌های مدل‌های محلی
RUN find /app -name "*.bin" -delete 2>/dev/null || true && \
    find /app -name "*.safetensors" -delete 2>/dev/null || true && \
    find /app -name "*.onnx" -delete 2>/dev/null || true

COPY start.sh /app/start.sh
RUN chmod +x /app/start.sh

EXPOSE 8080

CMD ["/app/start.sh"]
