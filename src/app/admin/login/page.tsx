"use client";

import { useState } from "react";

export default function AdminLoginPage() {
  const [token, setToken] = useState("");
  const [err, setErr] = useState("");

  async function submit() {
    setErr("");
    const resp = await fetch("/api/admin/login", {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ token }),
    });
    const data = await resp.json();
    if (!resp.ok) return setErr(data?.error || "Login failed");

    const next = new URLSearchParams(window.location.search).get("next") || "/admin/ai";
    window.location.href = next;
  }

  return (
    <main className="mx-auto max-w-lg space-y-3 p-6">
      <h1 className="text-2xl font-semibold">Admin Login</h1>
      <p className="opacity-70">Enter the admin token to continue.</p>

      <input
        className="w-full rounded-md border px-3 py-2"
        type="password"
        placeholder="ADMIN_TOKEN"
        value={token}
        onChange={(e) => setToken(e.target.value)}
      />

      <button className="rounded-md border px-3 py-2" onClick={() => submit()}>
        Sign in
      </button>

      {err && (
        <div className="text-sm" style={{ color: "crimson" }}>
          {err}
        </div>
      )}
    </main>
  );
}
