"use client";

import { useMemo, useState } from "react";

export default function AdminAIPage() {
  const [text, setText] = useState("Hello — please translate this into Chinese.");
  const [targetLang, setTargetLang] = useState<"zh" | "en">("zh");
  const [out, setOut] = useState<string>("");
  const [err, setErr] = useState<string>("");

  const hint = useMemo(() => (targetLang === "zh" ? "Chinese (中文)" : "English"), [targetLang]);

  async function translate() {
    setErr("");
    setOut("");
    try {
      const r = await fetch("/api/admin/ai/translate", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ text, targetLang }),
      });
      const data = await r.json();
      if (!r.ok) throw new Error(data?.error || "Request failed");
      setOut(data.translation || "");
    } catch (e: any) {
      setErr(e?.message || String(e));
    }
  }

  return (
    <main className="mx-auto max-w-3xl space-y-4 p-6">
      <h1 className="text-2xl font-semibold">Admin AI</h1>

      <div className="flex items-center gap-3">
        <label className="text-sm opacity-80">Target:</label>
        <select
          className="rounded border px-2 py-1"
          value={targetLang}
          onChange={(e) => setTargetLang(e.target.value as any)}
        >
          <option value="zh">Chinese</option>
          <option value="en">English</option>
        </select>
        <span className="text-sm opacity-60">({hint})</span>
      </div>

      <textarea
        className="min-h-[160px] w-full rounded border p-3"
        value={text}
        onChange={(e) => setText(e.target.value)}
      />

      <button className="rounded border px-4 py-2" onClick={translate}>
        Translate
      </button>

      {err && <div className="text-sm text-red-600">{err}</div>}

      {out && <div className="rounded border p-3 whitespace-pre-wrap">{out}</div>}
    </main>
  );
}
