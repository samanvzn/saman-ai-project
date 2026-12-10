"use client";

import { useState } from "react";

export default function Home() {
  const [messages, setMessages] = useState<{ role: string; content: string }[]>([]);
  const [input, setInput] = useState("");
  const [loading, setLoading] = useState(false);

  const sendMessage = async () => {
    if (!input.trim()) return;
    const newMessages = [...messages, { role: "user", content: input }];
    setMessages(newMessages);
    setInput("");
    setLoading(true);

    try {
      const response = await fetch("https://your-render-api.onrender.com/api/chat", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ messages: newMessages }),
      });
      const data = await response.json();
      setMessages([...newMessages, { role: "assistant", content: data.content }]);
    } catch (error) {
      setMessages([...newMessages, { role: "assistant", content: "خطا در ارتباط با سرور." }]);
    } finally {
      setLoading(false);
    }
  };

  return (
    <main className="flex min-h-screen flex-col items-center p-4 bg-gray-50">
      <h1 className="text-2xl font-bold mb-4">دستیار هوش مصنوعی من</h1>
      <div className="w-full max-w-2xl flex-1 overflow-y-auto border rounded-lg p-4 bg-white mb-4">
        {messages.map((msg, i) => (
          <div key={i} className={`mb-2 ${msg.role === "user" ? "text-left" : "text-right"}`}>
            <span className={`inline-block p-2 rounded-lg ${msg.role === "user" ? "bg-blue-100" : "bg-gray-100"}`}>
              {msg.content}
            </span>
          </div>
        ))}
        {loading && <p className="text-center text-gray-400">در حال تایپ...</p>}
      </div>
      <div className="w-full max-w-2xl flex gap-2">
        <input
          className="flex-1 border p-2 rounded-lg"
          value={input}
          onChange={(e) => setInput(e.target.value)}
          onKeyDown={(e) => e.key === "Enter" && sendMessage()}
          placeholder="پیام خود را بنویسید..."
        />
        <button className="bg-blue-600 text-white px-4 py-2 rounded-lg" onClick={sendMessage}>
          ارسال
        </button>
      </div>
    </main>
  );
}
