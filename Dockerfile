FROM ghcr.io/open-webui/open-webui:slim

# کپی کردن اسکریپت راه‌اندازی
COPY setup_openwebui.py /app/setup_openwebui.py

# نصب پکیج‌های لازم
RUN pip install requests

# اجرای اسکریپت و سپس اجرای Open WebUI
CMD ["sh", "-c", "python3 /app/setup_openwebui.py & /app/backend/start.sh"]
