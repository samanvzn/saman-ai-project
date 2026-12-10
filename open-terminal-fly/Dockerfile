FROM ghcr.io/open-webui/open-terminal:latest

USER root

RUN apt-get update && apt-get install -y unzip curl && \
    curl -L https://github.com/rclone/rclone/releases/download/v1.76.0/rclone-v1.76.0-linux-amd64.zip -o /tmp/rclone.zip && \
    unzip /tmp/rclone.zip -d /tmp/ && \
    mv /tmp/rclone-v1.76.0-linux-amd64/rclone /usr/local/bin/ && \
    chmod +x /usr/local/bin/rclone && \
    rm -rf /tmp/rclone* && \
    apt-get clean

RUN mkdir -p /etc/rclone
COPY rclone.conf /etc/rclone/rclone.conf
RUN chmod 644 /etc/rclone/rclone.conf

USER user
