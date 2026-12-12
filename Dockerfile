FROM ghcr.io/open-webui/open-webui:main

USER root

RUN apt-get update && apt-get install -y python3 python3-pip && pip3 install requests --break-system-packages

COPY setup_openwebui.py /app/setup_openwebui.py

USER user

# No entrypoint override - let Open WebUI start normally
