"use client";

import { useState } from "react";

export default function AdminDocsPage() {
  const [filename, setFilename] = useState("example.pdf");
  const [contentType, setContentType] = useState("application/pdf");
  const [key, setKey] = useState("docs/");
  const [msg, setMsg] = useState("");

  async function signUpload() {
    setMsg("");
    const r = await fetch("/api/admin/docs/sign-upload", {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ filename, contentType }),
    });
    const data = await r.json();
    if (!r.ok) return setMsg(`Error: ${data?.error || r.status}`);
    setKey(data.key);
    setMsg(`UPLOAD URL (PUT): ${data.url}`);
  }

  async function signDownload() {
    setMsg("");
    const r = await fetch("/api/admin/docs/sign-download", {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ key }),
    });
    const data = await r.json();
    if (!r.ok) return setMsg(`Error: ${data?.error || r.status}`);
    setMsg(`DOWNLOAD URL (GET): ${data.url}`);
  }

  return (
    <main className="mx-auto max-w-3xl space-y-4 p-6">
      <h1 className="text-2xl font-semibold">Admin Docs</h1>
      <p className="opacity-70">
        This is the scaffold for China-safe large file exchange using signed URLs.
      </p>

      <div className="space-y-3 rounded border p-4">
        <h2 className="font-medium">Generate signed upload URL</h2>
        <div className="grid grid-cols-1 gap-3 md:grid-cols-2">
          <input
            className="rounded border p-2"
            value={filename}
            onChange={(e) => setFilename(e.target.value)}
            placeholder="filename"
          />
          <input
            className="rounded border p-2"
            value={contentType}
            onChange={(e) => setContentType(e.target.value)}
            placeholder="content-type"
          />
        </div>
        <button className="rounded border px-4 py-2" onClick={signUpload}>
          Sign Upload
        </button>
      </div>

      <div className="space-y-3 rounded border p-4">
        <h2 className="font-medium">Generate signed download URL</h2>
        <input
          className="w-full rounded border p-2"
          value={key}
          onChange={(e) => setKey(e.target.value)}
          placeholder="docs/... key"
        />
        <button className="rounded border px-4 py-2" onClick={signDownload}>
          Sign Download
        </button>
      </div>

      {msg && <div className="rounded border p-3 text-sm whitespace-pre-wrap">{msg}</div>}
    </main>
  );
}
