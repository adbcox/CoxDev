import { NextResponse } from "next/server";
import { requireAdmin } from "@/lib/admin-auth";

function baseToChatCompletions(base: string) {
  const b = base.replace(/\/+$/, "");
  // If user already set a full path, keep it.
  if (b.endsWith("/chat/completions")) return b;
  if (b.endsWith("/v1/chat/completions")) return b;
  // Handle bases like https://ai.netlify.com/v1 or https://api.openai.com/v1
  if (b.endsWith("/v1")) return `${b}/chat/completions`;
  // Handle bases like https://ai.netlify.com
  return `${b}/v1/chat/completions`;
}

export async function POST(req: Request) {
  requireAdmin();

  const body = await req.json().catch(() => ({}));
  const text = body.text;
  const target = body.target ?? body.targetLang;

  if (!text || !target) {
    return NextResponse.json({ error: "Missing text or target language" }, { status: 400 });
  }

  const base = process.env.OPENAI_BASE_URL;
  const key = process.env.OPENAI_API_KEY;
  if (!base || !key) {
    return NextResponse.json(
      { error: "Missing OPENAI_BASE_URL or OPENAI_API_KEY" },
      { status: 500 },
    );
  }

  const url = baseToChatCompletions(base);

  const resp = await fetch(url, {
    method: "POST",
    headers: {
      "Content-Type": "application/json",
      Authorization: `Bearer ${key}`,
    },
    body: JSON.stringify({
      model: process.env.AI_MODEL || "gpt-4.1-mini",
      messages: [
        { role: "system", content: "You are a professional business translator." },
        { role: "user", content: `Translate the following text to ${target}:\n\n${text}` },
      ],
    }),
  });

  if (!resp.ok) {
    const errText = await resp.text().catch(() => "");
    return NextResponse.json(
      { error: `Upstream error ${resp.status}: ${errText}` },
      { status: 502 },
    );
  }

  const data = await resp.json().catch(() => ({}));
  const output = data?.choices?.[0]?.message?.content || "";
  return NextResponse.json({ output });
}
