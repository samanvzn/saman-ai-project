import os
import sqlite3
import json
import time
import subprocess

DB_PATH = "/app/backend/data/webui.db"
CONFIG_PATH = "/app/config.json"

def setup():
    print("Waiting for database...")
    time.sleep(15)
    
    # Download config.json from Google Drive using rclone
    print("Downloading config.json from Google Drive...")
    try:
        subprocess.run(
            ["rclone", "copy", "gdrive1:config.json", "/app/"],
            check=True,
            capture_output=True
        )
        print("Config downloaded successfully.")
    except Exception as e:
        print(f"Failed to download config: {e}")
        return
    
    if not os.path.exists(CONFIG_PATH):
        print("Config file not found.")
        return
    
    with open(CONFIG_PATH, 'r', encoding='utf-8') as f:
        config = json.load(f)
    
    github_tokens = config.get('github_tokens', {})
    gdrive_accounts = config.get('gdrive_accounts', {})
    
    conn = sqlite3.connect(DB_PATH)
    cursor = conn.cursor()

    cursor.execute("SELECT id FROM user WHERE role = 'admin' LIMIT 1")
    admin_row = cursor.fetchone()
    if not admin_row:
        print("Admin user not found.")
        return
    admin_id = admin_row[0]

    # 1. Create GitHub Tool
    tool_id = "github_manager"
    tool_content = """
import os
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
    print("GitHub tool created.")

    # 2. Create Model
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
    print("GitHub Manager model created.")

    # 3. Link tool to model
    cursor.execute("DELETE FROM model_tools WHERE model_id = ? AND tool_id = ?", (model_id, tool_id))
    try:
        cursor.execute("INSERT INTO model_tools (model_id, tool_id) VALUES (?, ?)", (model_id, tool_id))
        print("Tool linked to model.")
    except Exception as e:
        print(f"Link error: {e}")

    conn.commit()
    conn.close()
    print("Setup completed successfully.")

if __name__ == "__main__":
    setup()
