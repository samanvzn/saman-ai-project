import os
import sqlite3
import json
import time

DB_PATH = "/app/backend/data/webui.db"

def setup():
    print("⏳ در حال انتظار برای آماده شدن دیتابیس...")
    time.sleep(15)
    
    if not os.path.exists(DB_PATH):
        print("❌ دیتابیس پیدا نشد. لطفاً دوباره تلاش کنید.")
        return

    conn = sqlite3.connect(DB_PATH)
    cursor = conn.cursor()

    # ۱. ساخت ابزار گیت‌هاب
    tool_id = "github_manager"
    tool_content = """
import os
import requests

def get_user_info(account_name: str) -> str:
    accounts = {
        "Hooshai": os.getenv("GITHUB_TOKEN_HOOSHAI"),
        "Aisasanai": os.getenv("GITHUB_TOKEN_AISASANAI"),
        "Farboudyari": os.getenv("GITHUB_TOKEN_FARBOUDYARI"),
        "karavantarikh-ai": os.getenv("GITHUB_TOKEN_KARAVANTARIKH"),
        "chinafinds4-cyber": os.getenv("GITHUB_TOKEN_CHINAFINDS"),
        "navganta": os.getenv("GITHUB_TOKEN_NAVGATA"),
        "sarehaboud": os.getenv("GITHUB_TOKEN_SAREHABOUD"),
        "shibaamiri33": os.getenv("GITHUB_TOKEN_SHIBAAMIRI"),
    }
    token = accounts.get(account_name)
    if not token:
        return f"❌ توکن برای {account_name} تنظیم نشده است."
    headers = {"Authorization": f"token {token}"}
    res = requests.get("https://api.github.com/user", headers=headers)
    if res.status_code == 200:
        data = res.json()
        return f"✅ {account_name} (یوزرنیم: {data.get('login')} | مخازن: {data.get('public_repos')})"
    return f"❌ خطا: {res.status_code}"
"""
    
    cursor.execute("SELECT id FROM tool WHERE id = ?", (tool_id,))
    if not cursor.fetchone():
        cursor.execute(
            "INSERT INTO tool (id, user_id, name, content, meta, created_at, updated_at) VALUES (?, ?, ?, ?, ?, datetime('now'), datetime('now'))",
            (tool_id, "admin", "GitHub Manager", tool_content, json.dumps({"description": "اتصال به ۸ اکانت گیت‌هاب"}))
        )
        print("✅ ابزار گیت‌هاب ساخته شد.")
    else:
        print("ℹ️ ابزار گیت‌هاب از قبل وجود دارد.")

    # ۲. ساخت مدل جدید
    model_id = "github-manager"
    model_meta = {
        "description": "مدل متصل به گیت‌هاب",
        "toolIds": [tool_id]
    }
    
    cursor.execute("SELECT id FROM model WHERE id = ?", (model_id,))
    if not cursor.fetchone():
        cursor.execute(
            "INSERT INTO model (id, user_id, name, meta, params, created_at, updated_at) VALUES (?, ?, ?, ?, ?, datetime('now'), datetime('now'))",
            (model_id, "admin", "GitHub Manager", json.dumps(model_meta), json.dumps({"base_model_id": "auto-route"}))
        )
        print("✅ مدل GitHub Manager ساخته شد.")
    else:
        print("ℹ️ مدل GitHub Manager از قبل وجود دارد.")

    conn.commit()
    conn.close()
    print("🏁 عملیات به پایان رسید.")

if __name__ == "__main__":
    setup()
