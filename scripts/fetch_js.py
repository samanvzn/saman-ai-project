import sys
import os
from playwright.sync_api import sync_playwright

def fetch_js(url, output_path):
    with sync_playwright() as p:
        browser = p.chromium.launch(headless=True)
        page = browser.new_page()
        page.goto(url, wait_until="networkidle", timeout=60000)
        text = page.inner_text("body")
        browser.close()
    with open(output_path, "w", encoding="utf-8") as f:
        f.write(text)
    print("Fetched", len(text), "chars")

if __name__ == "__main__":
    fetch_js(sys.argv[1], sys.argv[2])
