import requests
import json
import os
from dotenv import load_dotenv

# آدرس Open WebUI روی Render
BASE_URL = "https://openwebui-github.onrender.com"

# خواندن توکن‌ها (اگر لازم بود)
load_dotenv('.env.local')

def main():
    print("🔍 در حال اتصال به Open WebUI...")
    
    # ۱. گرفتن لیست مدل‌ها (برای پیدا کردن auto-route)
    # (در اینجا فرض می‌کنیم مدل auto-route از قبل در Open WebUI تعریف شده)
    
    # ۲. ساخت مدل جدید
    print("🛠️ در حال ساخت مدل جدید (GitHub Manager)...")
    
    # این بخش نیاز به توکن ادمین Open WebUI دارد. 
    # چون ما از طریق API وارد نشدیم، باید از یک راه دیگر استفاده کنیم.
    
    print("⚠️ برای انجام این کار، نیاز به توکن ادمین Open WebUI داریم.")
    print("لطفاً به سایت Open WebUI برو، یک اکانت ادمین بساز و توکن API آن را بگیر.")
    print("سپس این اسکریپت را با توکن واقعی اجرا کن.")

if __name__ == "__main__":
    main()
