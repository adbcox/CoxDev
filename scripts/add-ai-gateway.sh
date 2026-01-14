#!/usr/bin/env bash
set -euo pipefail

echo "==> Adding AI Gateway translate endpoint..."

mkdir -p src/app/api/admin/ai

cat > src/app/api/admin/ai/translate/route.ts <<'EOF'
import { NextResponse } from "next/server";
import { requireAdmin } from "@/lib/admin-auth";

export async function POST(req: Request) {
  requireAdmin();

  const { text, target } = await req.json();

  if (!text || !target) {
    return NextResponse.json(
      { error: "Missing text or target language" },
      { status: 400 }
    );
  }

  const resp = await fetch(process.env.OPENAI_BASE_URL!, {
    method: "POST",
    headers: {
      "Content-Type": "application/json",
      "Authorization": `Bearer ${process.env.OPENAI_API_KEY}`,
    },
    body: JSON.stringify({
      model: process.env.AI_MODEL || "gpt-4.1-mini",
      messages: [
        {
          role: "system",
          content: "You are a professional business translator.",
        },
        {
          role: "user",
          content: `Translate the following text to ${target}:\n\n${text}`,
        },
      ],
    }),
  });

  if (!resp.ok) {
    const err = await resp.text();
    return NextResponse.json({ error: err }, { status: 500 });
  }

  const data = await resp.json();
  const output = data.choices?.[0]?.message?.content || "";

  return NextResponse.json({ output });
}
EOF

echo "==> AI translate endpoint added."
