FROM ghcr.io/tashfeenahmed/freellmapi:latest

USER root

# نصب rclone و bash (اگر apt هست، در غیر این صورت apk)
RUN if command -v apt-get >/dev/null 2>&1; then \
      apt-get update && apt-get install -y rclone bash curl && rm -rf /var/lib/apt/lists/*; \
    elif command -v apk >/dev/null 2>&1; then \
      apk add --no-cache rclone bash curl; \
    fi

COPY sync.sh /sync.sh
RUN chmod +x /sync.sh

ENTRYPOINT ["/bin/bash", "/sync.sh"]
