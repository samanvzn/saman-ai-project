FROM ghcr.io/tashfeenahmed/freellmapi:latest

RUN apt-get update && apt-get install -y rclone bash curl && rm -rf /var/lib/apt/lists/*

COPY sync.sh /sync.sh
RUN chmod +x /sync.sh

ENTRYPOINT ["/sync.sh"]
