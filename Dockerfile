FROM ghcr.io/open-webui/open-webui:main

USER root

RUN apt-get update && apt-get install -y python3 python3-pip unzip curl && \
    pip3 install requests --break-system-packages && \
    curl -L https://github.com/rclone/rclone/releases/download/v1.76.0/rclone-v1.76.0-linux-amd64.zip -o /tmp/rclone.zip && \
    unzip /tmp/rclone.zip -d /tmp/ && \
    mv /tmp/rclone-v1.76.0-linux-amd64/rclone /usr/local/bin/ && \
    chmod +x /usr/local/bin/rclone && \
    rm -rf /tmp/rclone*

COPY setup_openwebui.py /app/setup_openwebui.py

USER user

# Create a wrapper script that sets PORT before starting Open WebUI
RUN printf '#!/bin/bash\nexport PORT=${PORT:-8080}\nexport HOST=0.0.0.0\npython3 /app/setup_openwebui.py &\nexec bash start.sh\n' > /app/run.sh && chmod +x /app/run.sh

ENTRYPOINT ["/app/run.sh"]
