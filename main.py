from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel
import requests
import os

app = FastAPI()

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

FREELLMAPI_URL = os.getenv("FREELLMAPI_URL", "https://saman-free-llm-api.onrender.com/v1/chat/completions")

class ChatRequest(BaseModel):
    messages: list

@app.post("/api/chat")
async def chat(request: ChatRequest):
    try:
        response = requests.post(
            FREELLMAPI_URL,
            json={
                "model": "gemini-1.5-flash",
                "messages": request.messages
            },
            headers={"Content-Type": "application/json"},
            timeout=60
        )
        response.raise_for_status()
        data = response.json()
        return {"content": data["choices"][0]["message"]["content"]}
    except Exception as e:
        return {"content": f"خطا در ارتباط با هوش مصنوعی: {str(e)}"}

@app.get("/")
def read_root():
    return {"status": "ok", "message": "API is running!"}
