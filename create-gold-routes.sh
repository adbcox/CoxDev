#!/usr/bin/env bash
set -euo pipefail

# Create Admin pages
mkdir -p src/app/admin/ai src/app/admin/docs

cat > src/app/admin/ai/page.tsx <<'EOF'
"use client";

import { useMemo, useState } from "react";

type Locale = "en" | "zh-CN";

export default function AdminAIPage() {
  const [adminToken, setAdminToken] = useState("");
  const [text, setText] = useState("");
  const [out, setOut] = useState("");

  const headers = useMemo(
    () => ({ "Content-Type": "application/json", "x-admin-token": adminToken }),
    [adminToken]
  );

  async function translate() {
    setOut("");
    const resp = await fetch("/api/ai/translate", {
      method: "POST",
      headers,
      body: JSON.stringify({
        text,
        sourceLocale: "en" as Locale,
        targetLocale: "zh-CN" as Locale,
        tone: "formal",
      }),
    });
    const data = await resp.json();
    if (!resp.ok) throw new Error(data?.error || "Translate failed");
    setOut(data.translatedText);
  }

  return (
    <main className="mx-auto max-w-4xl p-6 space-y-4">
      <h1 className="text-2xl font-semibold">Admin AI</h1>

      <div className="rounded-xl border p-4 space-y-2">
        <div className="text-sm opacity-70">Admin Token</div>
        <input
          className="w-full rounded-md border px-3 py-2"
          type="password"
          placeholder="Paste ADMIN_TOKEN"
          value={adminToken}
          onChange={(e) => setAdminToken(e.target.value)}
        />
      </div>

      <textarea
        className="w-full rounded-md border px-3 py-2 h-36"
        placeholder="English text to translate..."
        value={text}
        onChange={(e) => setText(e.target.value)}
      />

      <button
        className="rounded-md border px-3 py-2"
        onClick={() => translate().catch((e) => alert(e.message))}
      >
        Translate EN → zh-CN
      </button>

      <textarea
        className="w-full rounded-md border px-3 py-2 h-36"
        value={out}
        readOnly
        placeholder="Output..."
      />

      <p className="text-sm opacity-70">
        This will work after Netlify AI Gateway is enabled + env vars are set in Netlify.
      </p>
    </main>
  );
}
EOF

cat > src/app/admin/docs/page.tsx <<'EOF'
"use client";

export default function AdminDocsPage() {
  return (
    <main className="mx-auto max-w-4xl p-6 space-y-2">
      <h1 className="text-2xl font-semibold">Admin Docs</h1>
      <p className="opacity-70">
        Signed upload/download endpoints will be enabled after DOCS_* env vars are set.
      </p>
    </main>
  );
}
EOF

# Create CSV API
mkdir -p src/app/api/export/csv

cat > src/app/api/export/csv/route.ts <<'EOF'
import { NextResponse } from "next/server";

function toCSV(rows: Record<string, any>[]) {
  const headers = Array.from(new Set(rows.flatMap((r) => Object.keys(r))));
  const esc = (v: any) => {
    const s = String(v ?? "");
    return /[,"\n]/.test(s) ? `"${s.replaceAll('"', '""')}"` : s;
  };
  const lines = [headers.join(","), ...rows.map((r) => headers.map((h) => esc(r[h])).join(","))];
  return lines.join("\n");
}

export async function GET() {
  const rows = [
    { sku: "A1", name: "Example", price: 12.34, currency: "USD" },
    { sku: "B2", name: "示例", price: 99.0, currency: "CNY" }
  ];

  const csv = toCSV(rows);
  return new NextResponse(csv, {
    headers: {
      "Content-Type": "text/csv; charset=utf-8",
      "Content-Disposition": "attachment; filename=export.csv",
      "Cache-Control": "no-store"
    }
  });
}
EOF

echo "Created routes/pages under src/app."
