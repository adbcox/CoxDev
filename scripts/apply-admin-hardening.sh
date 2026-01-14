#!/usr/bin/env bash
set -euo pipefail

echo "==> Applying admin hardening..."

test -d src/app || { echo "ERROR: src/app not found (run from repo root)"; exit 1; }
mkdir -p src/lib

cat > src/lib/admin-auth.ts <<'EOF'
import { headers } from "next/headers";
import { cookies } from "next/headers";

export function requireAdmin() {
  const adminCookie = cookies().get("admin")?.value;
  if (adminCookie === "1") return;

  const token = headers().get("x-admin-token");
  if (token && token === process.env.ADMIN_TOKEN) return;

  throw new Error("Unauthorized");
}
EOF
cat > src/middleware.ts <<'EOF'
import { NextResponse } from "next/server";
import type { NextRequest } from "next/server";

export const config = { matcher: ["/admin/:path*"] };

export function middleware(req: NextRequest) {
  if (req.nextUrl.pathname.startsWith("/admin/login")) {
    return NextResponse.next();
  }

  const admin = req.cookies.get("admin")?.value;
  if (admin === "1") return NextResponse.next();

  const url = req.nextUrl.clone();
  url.pathname = "/admin/login";
  url.searchParams.set("next", req.nextUrl.pathname);
  return NextResponse.redirect(url);
}
EOF

mkdir -p src/app/api/admin/login
cat > src/app/api/admin/login/route.ts <<'EOF'
import { NextResponse } from "next/server";

export async function POST(req: Request) {
  const { token } = await req.json().catch(() => ({ token: "" }));

  if (!process.env.ADMIN_TOKEN) {
    return NextResponse.json({ error: "ADMIN_TOKEN not set" }, { status: 500 });
  }
  if (!token || token !== process.env.ADMIN_TOKEN) {
    return NextResponse.json({ error: "Invalid token" }, { status: 401 });
  }

  const res = NextResponse.json({ ok: true });
  res.cookies.set("admin", "1", {
    httpOnly: true,
    sameSite: "lax",
    secure: process.env.NODE_ENV === "production",
    path: "/",
    maxAge: 60 * 60 * 8,
  });
  return res;
}
EOF

mkdir -p src/app/admin/login
cat > src/app/admin/login/page.tsx <<'EOF'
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
    <main className="mx-auto max-w-lg p-6 space-y-3">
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

      {err && <div className="text-sm" style={{ color: "crimson" }}>{err}</div>}
    </main>
  );
}
EOF

mkdir -p src/app/api/export/csv
cat > src/app/api/export/csv/route.ts <<'EOF'
import { NextResponse } from "next/server";
import { requireAdmin } from "@/lib/admin-auth";

export async function GET() {
  requireAdmin();

  const csv =
    "sku,name,price,currency\n" +
    "A1,Example,12.34,USD\n" +
    "B2,示例,99.0,CNY\n";

  return new NextResponse(csv, {
    headers: {
      "Content-Type": "text/csv; charset=utf-8",
      "Content-Disposition": "attachment; filename=export.csv",
      "Cache-Control": "no-store",
    },
  });
}
EOF

echo "==> Done."
