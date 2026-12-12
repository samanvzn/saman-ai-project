FROM ghcr.io/open-webui/open-webui:main

USER root

RUN apt-get update && apt-get install -y python3 python3-pip && pip3 install requests --break-system-packages

COPY setup_openwebui.py /app/setup_openwebui.py

RUN echo 'python3 /app/setup_openwebui.py &' > /app/start.sh && chmod +x /app/start.sh

USER user

ENTRYPOINT ["/app/start.sh"]

CMD ["bash", "-c", "bash start.sh & /app/backend/start.sh"]
