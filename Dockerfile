FROM ghcr.io/open-webui/open-webui:main

USER root

# Install Python dependencies
RUN apt-get update && apt-get install -y python3 python3-pip && \
    pip3 install requests --break-system-packages

# Copy setup script
COPY setup_openwebui.py /app/setup_openwebui.py

# Run setup script on startup (background process)
RUN echo '#!/bin/bash\npython3 /app/setup_openwebui.py &\n' > /app/start.sh && \
    chmod +x /app/start.sh

USER user

ENTRYPOINT ["/app/start.sh"]
CMD ["bash", "-c", "bash start.sh & /app/backend/start.sh"]
