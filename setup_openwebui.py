import os
import sqlite3
import json
import time
import subprocess
import sys

DB_PATH = "/app/backend/data/webui.db"
CONFIG_PATH = "/app/config.json"

def log(msg):
    print(f"[SETUP] {msg}", flush=True)

def wait_for_db(max_wait=120):
    start = time.time()
    while time.time() - start < max_wait:
        if os.path.exists(DB_PATH):
            try:
                conn = sqlite3.connect(DB_PATH)
                cursor = conn.cursor()
                cursor.execute("SELECT id FROM user WHERE role = 'admin' LIMIT 1")
                if cursor.fetchone():
                    conn.close()
                    log("Database is ready.")
                    return True
                conn.close()
            except Exception as e:
                log(f"DB check error: {e}")
        time.sleep(5)
    log("Timeout waiting for database.")
    return False

def setup():
    log("Starting setup...")
    
    if not wait_for_db():
        log("Failed to connect to database.")
        return
    
    # Download config.json from Google Drive
    log("Downloading config.json from Google Drive...")
    try:
        result = subprocess.run(
            ["rclone", "copy", "gdrive1:config.json", "/app/"],
            check=True,
            capture_output=True,
            text=True
        )
        log(f"rclone output: {result.stdout}")
        log(f"rclone error: {result.stderr}")
    except Exception as e:
        log(f"Failed to download config: {e}")
        return
    
    if not os.path.exists(CONFIG_PATH):
        log("Config file not found after download.")
        return
    
    with open(CONFIG_PATH, 'r', encoding='utf-8') as f:
        config = json.load(f)
    
    github_tokens = config.get('github_tokens', {})
    log(f"Loaded {len(github_tokens)} github tokens.")
    
    conn = sqlite3.connect(DB_PATH)
    cursor = conn.cursor()
    
    cursor.execute("SELECT id FROM user WHERE role = 'admin' LIMIT 1")
    admin_id = cursor.fetchone()[0]
    log(f"Admin ID: {admin_id}")
    
    # Create tool
    tool_id = "github_manager"
    tool_content = """
import requests
from typing import Optional

GITHUB_TOKENS = """ + json.dumps(github_tokens) + """

def _get_token(account_name: str) -> Optional[str]:
    return GITHUB_TOKENS.get(account_name)

def get_user_info(account_name: str) -> str:
    token = _get_token(account_name)
    if not token:
        return f"Token for {account_name} not set."
    headers = {"Authorization": f"token {token}"}
    res = requests.get("https://api.github.com/user", headers=headers)
    if res.status_code == 200:
        data = res.json()
        return f"OK {account_name} (login: {data.get('login')} | repos: {data.get('public_repos')})"
    return f"Error: {res.status_code}"

def create_repo(account_name: str, repo_name: str, private: bool = False) -> str:
    token = _get_token(account_name)
    if not token:
        return f"Token for {account_name} not set."
    headers = {"Authorization": f"token {token}", "Accept": "application/vnd.github.v3+json"}
    data = {"name": repo_name, "private": private}
    res = requests.post("https://api.github.com/user/repos", headers=headers, json=data)
    if res.status_code == 201:
        return f"Repo {repo_name} created for {account_name}."
    return f"Error: {res.status_code} - {res.text}"

def list_repos(account_name: str) -> str:
    token = _get_token(account_name)
    if not token:
        return f"Token for {account_name} not set."
    headers = {"Authorization": f"token {token}"}
    res = requests.get("https://api.github.com/user/repos", headers=headers)
    if res.status_code == 200:
        repos = res.json()
        repo_names = [repo["name"] for repo in repos]
        return f"Repos for {account_name}: {', '.join(repo_names)}"
    return f"Error: {res.status_code}"
"""
    
    cursor.execute("DELETE FROM tool WHERE id = ?", (tool_id,))
    cursor.execute(
        "INSERT INTO tool (id, user_id, name, content, meta, created_at, updated_at) VALUES (?, ?, ?, ?, ?, datetime('now'), datetime('now'))",
        (tool_id, admin_id, "GitHub Manager", tool_content, json.dumps({"description": "Connection to 8 GitHub accounts"}))
    )
    log("GitHub tool created.")
    
    # Create model
    model_id = "github-manager"
    model_meta = {
        "description": "Model connected to 8 GitHub accounts",
        "toolIds": [tool_id]
    }
    
    cursor.execute("DELETE FROM model WHERE id = ?", (model_id,))
    cursor.execute(
        "INSERT INTO model (id, user_id, name, meta, params, created_at, updated_at) VALUES (?, ?, ?, ?, ?, datetime('now'), datetime('now'))",
        (model_id, admin_id, "GitHub Manager", json.dumps(model_meta), json.dumps({"base_model_id": "auto-route"}))
    )
    log("GitHub Manager model created.")
    
    # Link
    cursor.execute("DELETE FROM model_tools WHERE model_id = ? AND tool_id = ?", (model_id, tool_id))
    cursor.execute("INSERT INTO model_tools (model_id, tool_id) VALUES (?, ?)", (model_id, tool_id))
    log("Tool linked to model.")
    
    conn.commit()
    conn.close()
    log("Setup completed successfully.")

if __name__ == "__main__":
    setup()
