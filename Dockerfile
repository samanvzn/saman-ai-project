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

RUN pip3 install pillow chromadb numpy black --break-system-packages || true

RUN rm -rf /root/.cache/pip && \
    find /app -name "*.pyc" -delete && \
    find /app -name "__pycache__" -type d -exec rm -rf {} + || true

# COPY setup_openwebui.py removed
COPY start.sh /app/start.sh
RUN chmod +x /app/start.sh


# ست کردن کلیدها مستقیم در Dockerfile (مقادیر رو با کلیدهای واقعی خودت جایگزین کن)
CMD ["/app/start.sh"]
