FROM ghcr.io/open-webui/open-terminal:latest

USER root

# نصب ابزارهای لازم و rclone
RUN apt-get update && apt-get install -y unzip curl && \
    curl -L https://github.com/rclone/rclone/releases/download/v1.76.0/rclone-v1.76.0-linux-amd64.zip -o /tmp/rclone.zip && \
    unzip /tmp/rclone.zip -d /tmp/ && \
    mv /tmp/rclone-v1.76.0-linux-amd64/rclone /usr/local/bin/ && \
    chmod +x /usr/local/bin/rclone && \
    rm -rf /tmp/rclone* && \
    apt-get clean

# کپی کردن فایل کانفیگ به مسیر کاربر
USER user
RUN mkdir -p /home/user/.config/rclone
COPY --chown=user:user rclone.conf /home/user/.config/rclone/rclone.conf
