#!/usr/bin/env bash
set -euo pipefail

# Canonical default (you told me this is the correct name going forward)
DEFAULT_SITE_URL="https://gold-netlify-next.netlify.app"

echo "==> Writing robots.ts..."
cat > src/app/robots.ts <<'TS'
import type { MetadataRoute } from "next";

const siteUrl = process.env.SITE_URL || process.env.NEXT_PUBLIC_SITE_URL || "https://gold-netlify-next.netlify.app";

export default function robots(): MetadataRoute.Robots {
  return {
    rules: [
      {
        userAgent: "*",
        allow: "/",
      },
    ],
    sitemap: `${siteUrl.replace(/\/$/, "")}/sitemap.xml`,
    host: siteUrl.replace(/\/$/, ""),
  };
}
TS

echo "==> Writing sitemap.ts (EN/ZH + docs)..."
cat > src/app/sitemap.ts <<'TS'
import type { MetadataRoute } from "next";
import fs from "node:fs";
import path from "node:path";

const siteUrl =
  process.env.SITE_URL || process.env.NEXT_PUBLIC_SITE_URL || "https://gold-netlify-next.netlify.app";

function base(url: string) {
  return url.replace(/\/$/, "");
}

function listMarkdownSlugs(dir: string): string[] {
  if (!fs.existsSync(dir)) return [];
  return fs
    .readdirSync(dir)
    .filter((f) => f.endsWith(".md"))
    .map((f) => f.replace(/\.md$/, ""))
    .filter((slug) => slug && slug.toLowerCase() !== "readme");
}

export default function sitemap(): MetadataRoute.Sitemap {
  const url = base(siteUrl);

  // Static language roots (you already serve /en and /zh)
  const entries: MetadataRoute.Sitemap = [
    { url: `${url}/`, changeFrequency: "weekly", priority: 1.0 },
    { url: `${url}/en`, changeFrequency: "weekly", priority: 0.9 },
    { url: `${url}/zh`, changeFrequency: "weekly", priority: 0.9 },

    // Docs index
    { url: `${url}/en/docs`, changeFrequency: "weekly", priority: 0.6 },
    { url: `${url}/zh/docs`, changeFrequency: "weekly", priority: 0.6 },
  ];

  // Include each markdown doc page if present
  const enDocsDir = path.join(process.cwd(), "content", "docs", "en");
  const zhDocsDir = path.join(process.cwd(), "content", "docs", "zh");

  const enSlugs = listMarkdownSlugs(enDocsDir);
  const zhSlugs = listMarkdownSlugs(zhDocsDir);

  for (const slug of enSlugs) {
    entries.push({
      url: `${url}/en/docs/${slug}`,
      changeFrequency: "monthly",
      priority: 0.5,
    });
  }

  for (const slug of zhSlugs) {
    entries.push({
      url: `${url}/zh/docs/${slug}`,
      changeFrequency: "monthly",
      priority: 0.5,
    });
  }

  return entries;
}
TS

echo "==> Updating src/app/layout.tsx metadata (safe defaults)..."

# Patch layout.tsx by inserting metadata export if missing
node - <<'NODE'
const fs = require("fs");
const file = "src/app/layout.tsx";
if (!fs.existsSync(file)) {
  console.log("layout.tsx not found at src/app/layout.tsx — skipping metadata patch.");
  process.exit(0);
}

let s = fs.readFileSync(file, "utf8");

if (!s.includes("export const metadata")) {
  // Ensure Metadata import exists
  if (!s.includes("import type { Metadata")) {
    // Add Metadata import after existing imports (or at top)
    const lines = s.split("\n");
    let insertAt = 0;
    while (insertAt < lines.length && lines[insertAt].startsWith("import")) insertAt++;
    lines.splice(insertAt, 0, 'import type { Metadata } from "next";');
    s = lines.join("\n");
  }

  const metadataBlock = `
export const metadata: Metadata = {
  metadataBase: new URL(process.env.SITE_URL || process.env.NEXT_PUBLIC_SITE_URL || "https://gold-netlify-next.netlify.app"),
  title: {
    default: "Gold Netlify Next",
    template: "%s | Gold Netlify Next",
  },
  description: "Enterprise baseline Next.js + Netlify blueprint.",
  openGraph: {
    type: "website",
    siteName: "Gold Netlify Next",
    title: "Gold Netlify Next",
    description: "Enterprise baseline Next.js + Netlify blueprint.",
    url: "/",
  },
  twitter: {
    card: "summary_large_image",
    title: "Gold Netlify Next",
    description: "Enterprise baseline Next.js + Netlify blueprint.",
  },
};
`.trim();

  // Insert metadata block after globals.css import if possible, otherwise near top
  if (s.includes('import "./globals.css";')) {
    s = s.replace('import "./globals.css";', 'import "./globals.css";\n\n' + metadataBlock + "\n");
  } else {
    s = metadataBlock + "\n\n" + s;
  }

  fs.writeFileSync(file, s);
  console.log("Added metadata export to src/app/layout.tsx");
} else {
  console.log("metadata already present in src/app/layout.tsx — no change");
}
NODE

echo "==> Writing .env.example additions (SITE_URL)..."
if [ -f .env.example ]; then
  if ! grep -q '^SITE_URL=' .env.example; then
    {
      echo ""
      echo "# Canonical site URL used for sitemap/robots metadataBase"
      echo "SITE_URL=$DEFAULT_SITE_URL"
    } >> .env.example
    echo "Updated .env.example"
  else
    echo ".env.example already has SITE_URL"
  fi
else
  cat > .env.example <<ENV
# Canonical site URL used for sitemap/robots metadataBase
SITE_URL=$DEFAULT_SITE_URL
ENV
  echo "Created .env.example"
fi

echo
echo "==> Done."
echo "Next:"
echo "  1) Local test:"
echo "     npm run dev"
echo "     open http://localhost:<port>/robots.txt"
echo "     open http://localhost:<port>/sitemap.xml"
echo "  2) Commit:"
echo "     git add -A && git commit -m \"SEO baseline: robots + sitemap + metadata\" && git push"
