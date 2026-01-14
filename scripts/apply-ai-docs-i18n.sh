#!/usr/bin/env bash
set -euo pipefail

echo "==> Writing AI translate API..."
mkdir -p src/app/api/admin/ai/translate
cat > src/app/api/admin/ai/translate/route.ts <<'TS'
import { NextResponse } from "next/server";
import { requireAdmin } from "@/lib/admin-auth";

export async function POST(req: Request) {
  await requireAdmin();

  const body = await req.json().catch(() => ({}));
  const text = String(body?.text ?? "");
  const targetLang = String(body?.targetLang ?? "zh");

  if (!text.trim()) {
    return NextResponse.json({ error: "Missing text" }, { status: 400 });
  }

  const base = process.env.OPENAI_BASE_URL;
  const key = process.env.OPENAI_API_KEY;
  const model = process.env.AI_MODEL || "gpt-4.1-mini";

  if (!base || !key) {
    return NextResponse.json(
      { error: "Missing OPENAI_BASE_URL / OPENAI_API_KEY" },
      { status: 500 }
    );
  }

  // Netlify AI Gateway speaks OpenAI-compatible routes
  const r = await fetch(`${base}/chat/completions`, {
    method: "POST",
    headers: {
      "Content-Type": "application/json",
      Authorization: `Bearer ${key}`,
    },
    body: JSON.stringify({
      model,
      messages: [
        {
          role: "system",
          content:
            "You are a professional translator. Preserve meaning, tone, and proper nouns. Output only the translation.",
        },
        {
          role: "user",
          content: `Translate to ${targetLang}:\n\n${text}`,
        },
      ],
      temperature: 0.2,
    }),
  });

  const data = await r.json().catch(() => null);

  if (!r.ok) {
    return NextResponse.json(
      { error: "AI request failed", status: r.status, data },
      { status: 502 }
    );
  }

  const translation = data?.choices?.[0]?.message?.content ?? "";
  return NextResponse.json({ translation });
}
TS

echo "==> Writing Admin AI UI..."
mkdir -p src/app/admin/ai
cat > src/app/admin/ai/page.tsx <<'TSX'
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
    <main className="mx-auto max-w-3xl p-6 space-y-4">
      <h1 className="text-2xl font-semibold">Admin AI</h1>

      <div className="flex gap-3 items-center">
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
        className="w-full min-h-[160px] rounded border p-3"
        value={text}
        onChange={(e) => setText(e.target.value)}
      />

      <button className="rounded border px-4 py-2" onClick={translate}>
        Translate
      </button>

      {err && <div className="text-sm text-red-600">{err}</div>}

      {out && (
        <div className="rounded border p-3 whitespace-pre-wrap">
          {out}
        </div>
      )}
    </main>
  );
}
TSX

echo "==> Writing Signed URL scaffold (S3-compatible)..."
mkdir -p src/lib
cat > src/lib/s3.ts <<'TS'
import { S3Client } from "@aws-sdk/client-s3";

function required(name: string): string {
  const v = process.env[name];
  if (!v) throw new Error(`Missing env var: ${name}`);
  return v;
}

// Supports AWS S3, Cloudflare R2, MinIO, etc.
export function makeS3() {
  const region = process.env.DOCS_S3_REGION || "auto";
  const endpoint = process.env.DOCS_S3_ENDPOINT; // optional (R2/MinIO)
  const accessKeyId = required("DOCS_S3_ACCESS_KEY_ID");
  const secretAccessKey = required("DOCS_S3_SECRET_ACCESS_KEY");

  return new S3Client({
    region,
    endpoint: endpoint || undefined,
    forcePathStyle: !!endpoint, // helps non-AWS providers
    credentials: { accessKeyId, secretAccessKey },
  });
}

export function docsBucket(): string {
  return required("DOCS_S3_BUCKET");
}
TS

mkdir -p src/app/api/admin/docs/sign-upload
cat > src/app/api/admin/docs/sign-upload/route.ts <<'TS'
import { NextResponse } from "next/server";
import { requireAdmin } from "@/lib/admin-auth";
import { PutObjectCommand } from "@aws-sdk/client-s3";
import { getSignedUrl } from "@aws-sdk/s3-request-presigner";
import crypto from "crypto";
import { makeS3, docsBucket } from "@/lib/s3";

export async function POST(req: Request) {
  await requireAdmin();

  const body = await req.json().catch(() => ({}));
  const filename = String(body?.filename ?? "upload.bin");
  const contentType = String(body?.contentType ?? "application/octet-stream");

  // keep keys safe + deterministic
  const safeName = filename.replace(/[^a-zA-Z0-9._-]/g, "_");
  const key = `docs/${new Date().toISOString().slice(0, 10)}/${crypto.randomBytes(8).toString("hex")}-${safeName}`;

  const s3 = makeS3();
  const Bucket = docsBucket();

  const cmd = new PutObjectCommand({
    Bucket,
    Key: key,
    ContentType: contentType,
  });

  const url = await getSignedUrl(s3, cmd, { expiresIn: 60 * 10 }); // 10 min
  return NextResponse.json({ key, url, method: "PUT" });
}
TS

mkdir -p src/app/api/admin/docs/sign-download
cat > src/app/api/admin/docs/sign-download/route.ts <<'TS'
import { NextResponse } from "next/server";
import { requireAdmin } from "@/lib/admin-auth";
import { GetObjectCommand } from "@aws-sdk/client-s3";
import { getSignedUrl } from "@aws-sdk/s3-request-presigner";
import { makeS3, docsBucket } from "@/lib/s3";

export async function POST(req: Request) {
  await requireAdmin();

  const body = await req.json().catch(() => ({}));
  const key = String(body?.key ?? "");
  if (!key.startsWith("docs/")) {
    return NextResponse.json({ error: "Invalid key" }, { status: 400 });
  }

  const s3 = makeS3();
  const Bucket = docsBucket();

  const cmd = new GetObjectCommand({ Bucket, Key: key });
  const url = await getSignedUrl(s3, cmd, { expiresIn: 60 * 10 }); // 10 min
  return NextResponse.json({ key, url, method: "GET" });
}
TS

echo "==> Writing Admin Docs UI (simple presign console)..."
mkdir -p src/app/admin/docs
cat > src/app/admin/docs/page.tsx <<'TSX'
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
    <main className="mx-auto max-w-3xl p-6 space-y-4">
      <h1 className="text-2xl font-semibold">Admin Docs</h1>
      <p className="opacity-70">
        This is the scaffold for China-safe large file exchange using signed URLs.
      </p>

      <div className="rounded border p-4 space-y-3">
        <h2 className="font-medium">Generate signed upload URL</h2>
        <div className="grid grid-cols-1 md:grid-cols-2 gap-3">
          <input className="rounded border p-2" value={filename} onChange={(e) => setFilename(e.target.value)} placeholder="filename" />
          <input className="rounded border p-2" value={contentType} onChange={(e) => setContentType(e.target.value)} placeholder="content-type" />
        </div>
        <button className="rounded border px-4 py-2" onClick={signUpload}>
          Sign Upload
        </button>
      </div>

      <div className="rounded border p-4 space-y-3">
        <h2 className="font-medium">Generate signed download URL</h2>
        <input className="rounded border p-2 w-full" value={key} onChange={(e) => setKey(e.target.value)} placeholder="docs/... key" />
        <button className="rounded border px-4 py-2" onClick={signDownload}>
          Sign Download
        </button>
      </div>

      {msg && (
        <div className="rounded border p-3 text-sm whitespace-pre-wrap">
          {msg}
        </div>
      )}
    </main>
  );
}
TSX

echo "==> Writing i18n dictionaries + /en and /zh routes..."
mkdir -p src/i18n
cat > src/i18n/en.ts <<'TS'
export default {
  title: "Gold Platform",
  tagline: "Enterprise-grade AI-enabled web platform.",
  admin: "Admin Login",
};
TS

cat > src/i18n/zh.ts <<'TS'
export default {
  title: "Gold 平台",
  tagline: "企业级 AI 赋能网站平台。",
  admin: "管理员登录",
};
TS

mkdir -p src/lib
cat > src/lib/i18n.ts <<'TS'
import en from "@/i18n/en";
import zh from "@/i18n/zh";

export type Lang = "en" | "zh";

export function normalizeLang(input: string | undefined): Lang {
  return input === "zh" ? "zh" : "en";
}

export function t(lang: Lang) {
  return lang === "zh" ? zh : en;
}
TS

mkdir -p src/app/[lang]
cat > src/app/[lang]/layout.tsx <<'TSX'
import type { ReactNode } from "react";
import { normalizeLang, t } from "@/lib/i18n";

export default function LangLayout({
  children,
  params,
}: {
  children: ReactNode;
  params: { lang: string };
}) {
  const lang = normalizeLang(params.lang);
  const strings = t(lang);

  return (
    <div className="mx-auto max-w-4xl p-6 space-y-6">
      <header className="flex items-center justify-between">
        <div>
          <div className="text-xl font-semibold">{strings.title}</div>
          <div className="text-sm opacity-70">{strings.tagline}</div>
        </div>
        <nav className="flex gap-3 text-sm">
          <a className="underline" href="/en">EN</a>
          <a className="underline" href="/zh">中文</a>
          <a className="underline" href="/admin/login">Admin</a>
        </nav>
      </header>

      {children}
    </div>
  );
}
TSX

cat > src/app/[lang]/page.tsx <<'TSX'
import { normalizeLang, t } from "@/lib/i18n";

export default function LangHome({ params }: { params: { lang: string } }) {
  const lang = normalizeLang(params.lang);
  const strings = t(lang);

  return (
    <main className="space-y-4">
      <h1 className="text-3xl font-bold">{strings.title}</h1>
      <p className="text-lg opacity-80">{strings.tagline}</p>

      <div className="flex gap-3">
        <a className="rounded border px-4 py-2" href="/admin/login">
          {strings.admin}
        </a>
      </div>
    </main>
  );
}
TSX

echo
echo "==> Done. Next: local check"
