#!/bin/bash
RENDER_API_KEY="rnd_icLAzYPAnE4vvtuY6m2qLLR1Xs1u"
SERVICE_ID="srv-dcedksugekts73bhgaj0"

echo "🔑 در حال خواندن توکن‌ها از .env.local..."
if [ ! -f .env.local ]; then
    echo "❌ فایل .env.local پیدا نشد. لطفاً ابتدا آن را بسازید."
    exit 1
fi

while IFS='=' read -r key value; do
    if [[ -z "$key" || "$key" == \#* ]]; then continue; fi
    echo "📤 در حال ارسال $key به Render..."
    curl -s -X POST "https://api.render.com/v1/services/$SERVICE_ID/env-vars" \
        -H "Authorization: Bearer $RENDER_API_KEY" \
        -H "Content-Type: application/json" \
        -d "[{\"key\": \"$key\", \"value\": \"$value\"}]" > /dev/null
    echo "   ✅ $key ارسال شد."
done < .env.local

echo "🏁 عملیات به پایان رسید. حالا به Render بروید و سرویس را ری‌استارت کنید."
