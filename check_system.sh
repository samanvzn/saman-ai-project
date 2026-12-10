#!/bin/bash
echo "=========================================="
echo "   🚀 تست سلامت سیستم امپراتوری دیجیتال   "
echo "=========================================="

# ۱. تست Flyctl (مدیریت Open WebUI و Open Terminal)
echo -n "🔹 [۱/۵] Flyctl (Open WebUI & Open Terminal): "
if command -v flyctl &> /dev/null; then
    echo "✅ نصب است"
else
    echo "❌ نصب نیست (از دستور curl -L https://fly.io/install.sh | sh استفاده کن)"
fi

# ۲. تست Open WebUI (پینگ کردن آدرس)
echo -n "🔹 [۲/۵] Open WebUI (saman-ai-project.fly.dev): "
if curl -s -o /dev/null -w "%{http_code}" https://saman-ai-project.fly.dev/ | grep -q "200\|302\|307"; then
    echo "✅ در دسترس است"
else
    echo "❌ در دسترس نیست (ممکن است سرور خوابیده باشد)"
fi

# ۳. تست Open Terminal (پینگ کردن آدرس)
echo -n "🔹 [۳/۵] Open Terminal (saman-open-terminal.fly.dev): "
if curl -s -o /dev/null -w "%{http_code}" https://saman-open-terminal.fly.dev/ | grep -q "200\|302\|307"; then
    echo "✅ در دسترس است"
else
    echo "❌ در دسترس نیست (ممکن است سرور خوابیده باشد)"
fi

# ۴. تست FreeLLMAPI (اگر آدرسش را داری، اینجا بگذار)
echo -n "🔹 [۴/۵] FreeLLMAPI (مغز سیستم): "
echo "⚠️  نیاز به آدرس دستی دارد (آدرس Render خود را در اسکریپت جایگزین کن)"

# ۵. تست rclone در Open Terminal (با SSH)
echo -n "🔹 [۵/۵] اتصال rclone به گوگل درایو (داخل سرور Open Terminal): "
if flyctl ssh console -a saman-open-terminal -C "rclone ls gdrive:" &> /tmp/rclone_test.log; then
    if grep -q "test.txt" /tmp/rclone_test.log; then
        echo "✅ متصل است (فایل test.txt پیدا شد)"
    else
        echo "⚠️ متصل است اما فایل test.txt پیدا نشد"
    fi
else
    echo "❌ خطا در اتصال (شاید سرور خوابیده یا rclone نصب نیست)"
fi

echo "=========================================="
echo "   پایان تست. اگر همه ✅ بودند، آماده‌ای!   "
echo "=========================================="
