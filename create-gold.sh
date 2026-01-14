#!/usr/bin/env bash
set -euo pipefail

# Netlify config (pin Node 22)
cat > netlify.toml <<'ETOML'
[build]
  command = "npm run build"
  publish = ".next"

[build.environment]
  NODE_VERSION = "22"
ETOML

echo "22" > .nvmrc

mkdir -p src/app/admin/ai src/app/admin/docs src/app/api/export/csv

cat > src/app/admin/ai/page.tsx <<'EOF'
export default function AdminAIPage() {
  return (
    <main style={{ padding: 24 }}>
      <h1>Admin AI</h1>
      <p>Scaffold page (AI endpoint wired next).</p>
    </main>
  );
}
EOF

cat > src/app/admin/docs/page.tsx <<'EOF'
export default function AdminDocsPage() {
  return (
    <main style={{ padding: 24 }}>
      <h1>Admin Docs</h1>
      <p>Scaffold page (signed URL endpoints wired next).</p>
    </main>
  );
}
EOF

cat > src/app/api/export/csv/route.ts <<'EOF'
import { NextResponse } from "next/server";

export async function GET() {
  const csv = "sku,name,price,currency\nA1,Example,12.34,USD\nB2,示例,99.0,CNY\n";
  return new NextResponse(csv, {
    headers: {
      "Content-Type": "text/csv; charset=utf-8",
      "Content-Disposition": "attachment; filename=export.csv",
      "Cache-Control": "no-store",
    },
  });
}
EOF

# Force webpack dev server (avoid turbopack route weirdness)
node - <<'NODE'
const fs = require("fs");
const p = JSON.parse(fs.readFileSync("package.json","utf8"));
p.scripts = p.scripts || {};
p.scripts.dev = "next dev --turbo false";
fs.writeFileSync("package.json", JSON.stringify(p, null, 2) + "\n");
NODE

echo "Gold scaffold created."
