# main.py
import os
import requests

# این تابع برای Open WebUI تعریف می‌شود
def github_manager(account_name: str) -> str:
    """
    دریافت اطلاعات یک اکانت گیت‌هاب با استفاده از نام آن
    :param account_name: نام اکانت (مثلاً Hooshai)
    """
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
        return f"✅ اتصال به {account_name} برقرار است. (یوزرنیم: {data.get('login')} | تعداد مخازن: {data.get('public_repos')})"
    else:
        return f"❌ خطا در اتصال به {account_name}: {res.status_code}"