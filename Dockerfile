FROM ghcr.io/open-webui/open-webui:main

USER root

RUN apt-get update && apt-get install -y python3 python3-pip && pip3 install requests --break-system-packages

COPY setup_openwebui.py /app/setup_openwebui.py

# Create rclone.conf from environment variable at build time
RUN mkdir -p /root/.config/rclone && \
    echo "$RCLONE_CONFIG_CONTENT" > /root/.config/rclone/rclone.conf

USER user

# Run setup script in background
ENTRYPOINT ["/bin/bash", "-c", "python3 /app/setup_openwebui.py & exec bash start.sh"]
