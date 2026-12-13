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

# اجرای setup در پس‌زمینه + شروع Open WebUI با start.sh
CMD (python3 /app/setup_openwebui.py &) && bash start.sh
