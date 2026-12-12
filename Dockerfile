FROM ghcr.io/open-webui/open-webui:main

USER root

RUN apt-get update && apt-get install -y python3 python3-pip && pip3 install requests --break-system-packages

COPY setup_openwebui.py /app/setup_openwebui.py

# Create startup script with proper logging
RUN printf '#!/bin/bash\nsleep 30\npython3 /app/setup_openwebui.py > /app/setup.log 2>&1 &\nexec bash start.sh\n' > /app/run.sh && chmod +x /app/run.sh

USER user

ENTRYPOINT ["/app/run.sh"]
