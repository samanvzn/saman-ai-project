import os
import sqlite3
import json
import time
import uuid

DB_PATH = "/app/backend/data/webui.db"

def setup():
    print("⏳ در حال انتظار برای آماده شدن دیتابیس...")
    time.sleep(15)
    
    if not os.path.exists(DB_PATH):
        print("❌ دیتابیس پیدا نشد. لطفاً دوباره تلاش کنید.")
        return

    conn = sqlite3.connect(DB_PATH)
    cursor = conn.cursor()

    # دریافت UUID کاربر ادمین
    cursor.execute("SELECT id FROM user WHERE role = 'admin' LIMIT 1")
    admin_row = cursor.fetchone()
    if not admin_row:
        print("❌ کاربر ادمین پیدا نشد. لطفاً ابتدا یک ادمین بسازید.")
        return
    admin_id = admin_row[0]

    # ۱. ساخت ابزار گیت‌هاب (کامل)
    tool_id = "github_manager"
    tool_content = """
import os
import requests
from typing import Optional

def _get_token(account_name: str) -> Optional[str]:
    accounts = {
        "Hooshai": os.getenv("GITHUB_TOKEN_HOOSHAI"),
        "aisasanai": os.getenv("GITHUB_TOKEN_AISASANAI"),
        "farboudyari": os.getenv("GITHUB_TOKEN_FARBOUDYARI"),
        "karavantarikh-ai": os.getenv("GITHUB_TOKEN_KARAVANTARIKH"),
        "chinafinds4-cyber": os.getenv("GITHUB_TOKEN_CHINAFINDS"),
        "navganta": os.getenv("GITHUB_TOKEN_NAVGATA"),
        "sarehaboud": os.getenv("GITHUB_TOKEN_SAREHABOUD"),
        "shibaamiri33": os.getenv("GITHUB_TOKEN_SHIBAAMIRI"),
    }
    return accounts.get(account_name)

def get_user_info(account_name: str) -> str:
    \"\"\"Get user information for a specific GitHub account.\"\"\"
    token = _get_token(account_name)
    if not token:
        return f"❌ توکن برای {account_name} تنظیم نشده است."
    headers = {"Authorization": f"token {token}"}
    res = requests.get("https://api.github.com/user", headers=headers)
    if res.status_code == 200:
        data = res.json()
        return f"✅ {account_name} (یوزرنیم: {data.get('login')} | مخازن: {data.get('public_repos')})"
    return f"❌ خطا: {res.status_code}"

def create_repo(account_name: str, repo_name: str, private: bool = False) -> str:
    \"\"\"Create a new repository for a specific GitHub account.\"\"\"
    token = _get_token(account_name)
    if not token:
        return f"❌ توکن برای {account_name} تنظیم نشده است."
    headers = {"Authorization": f"token {token}", "Accept": "application/vnd.github.v3+json"}
    data = {"name": repo_name, "private": private}
    res = requests.post("https://api.github.com/user/repos", headers=headers, json=data)
    if res.status_code == 201:
        return f"✅ ریپازیتوری {repo_name} برای {account_name} ساخته شد."
    return f"❌ خطا: {res.status_code} - {res.text}"

def list_repos(account_name: str) -> str:
    \"\"\"List all repositories for a specific GitHub account.\"\"\"
    token = _get_token(account_name)
    if not token:
        return f"❌ توکن برای {account_name} تنظیم نشده است."
    headers = {"Authorization": f"token {token}"}
    res = requests.get("https://api.github.com/user/repos", headers=headers)
    if res.status_code == 200:
        repos = res.json()
        repo_names = [repo["name"] for repo in repos]
        return f"📁 مخازن {account_name}: {', '.join(repo_names)}"
    return f"❌ خطا: {res.status_code}"
"""
    
    # حذف ابزار قبلی (اگر وجود دارد)
    cursor.execute("DELETE FROM tool WHERE id = ?", (tool_id,))
    
    # درج ابزار جدید
    cursor.execute(
        "INSERT INTO tool (id, user_id, name, content, meta, created_at, updated_at) VALUES (?, ?, ?, ?, ?, datetime('now'), datetime('now'))",
        (tool_id, admin_id, "GitHub Manager", tool_content, json.dumps({"description": "اتصال به ۸ اکانت گیت‌هاب"}))
    )
    print("✅ ابزار گیت‌هاب ساخته شد.")

    # ۲. ساخت مدل جدید
    model_id = "github-manager"
    model_meta = {
        "description": "مدل متصل به ۸ اکانت گیت‌هاب",
        "toolIds": [tool_id]
    }
    
    # حذف مدل قبلی (اگر وجود دارد)
    cursor.execute("DELETE FROM model WHERE id = ?", (model_id,))
    
    # درج مدل جدید
    cursor.execute(
        "INSERT INTO model (id, user_id, name, meta, params, created_at, updated_at) VALUES (?, ?, ?, ?, ?, datetime('now'), datetime('now'))",
        (model_id, admin_id, "GitHub Manager", json.dumps(model_meta), json.dumps({"base_model_id": "auto-route"}))
    )
    print("✅ مدل GitHub Manager ساخته شد.")

    # ۳. لینک کردن ابزار به مدل (در جدول model_tools)
    cursor.execute("DELETE FROM model_tools WHERE model_id = ? AND tool_id = ?", (model_id, tool_id))
    try:
        cursor.execute("INSERT INTO model_tools (model_id, tool_id) VALUES (?, ?)", (model_id, tool_id))
        print("✅ ابزار به مدل لینک شد.")
    except Exception as e:
        print(f"⚠️ خطا در لینک کردن ابزار: {e}")

    conn.commit()
    conn.close()
    print("🏁 عملیات با موفقیت به پایان رسید.")

if __name__ == "__main__":
    setup()
