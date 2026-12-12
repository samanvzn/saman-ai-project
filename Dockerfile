FROM ghcr.io/open-webui/open-webui:main

USER root

RUN apt-get update && apt-get install -y python3 python3-pip && pip3 install requests --break-system-packages

COPY setup_openwebui.py /app/setup_openwebui.py

# Create a startup script that runs setup in background then starts Open WebUI
RUN printf '#!/bin/bash\npython3 /app/setup_openwebui.py &\nexec /app/backend/start.sh\n' > /app/run.sh && chmod +x /app/run.sh

USER user

ENTRYPOINT ["/app/run.sh"]
