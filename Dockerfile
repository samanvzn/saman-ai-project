# استفاده از ایمیج رسمی و لایت Open WebUI
FROM ghcr.io/open-webui/open-webui:slim

# تنظیمات محیطی برای اتصال به freellmapi
ENV OPENAI_API_BASE_URL=https://saman-free-llm-api.onrender.com/v1
ENV OPENAI_API_KEY=freellmapi-53168dc3d42222781f7e43fde636a96c795553e165200817
ENV ENABLE_OLLAMA_API=false
ENV ENABLE_OPENAI_API=true
ENV ENABLE_RAG_WEB_SEARCH=false
ENV ENABLE_IMAGE_GENERATION=false

# تنظیم مدل پیش‌فرض (اختیاری)
ENV DEFAULT_MODELS=auto-route
