#!/usr/bin/env bash
set -euo pipefail

echo "==> Creating content directories..."
mkdir -p content/docs/en content/docs/zh

echo "==> Adding starter docs..."
cat > content/docs/en/getting-started.md <<'MD'
---
title: Getting Started
summary: How to use the Gold Platform blueprint.
---

# Getting Started

This site is built from the **Gold Platform** blueprint.

## What you get

- Next.js App Router (`src/`)
- Admin area (cookie auth)
- Signed URL doc exchange scaffold
- i18n routes (`/en`, `/zh`)

## Next steps

1. Add docs in `content/docs/en` and `content/docs/zh`
2. Link them from your pages
3. Deploy via GitHub → Netlify
MD

cat > content/docs/zh/getting-started.md <<'MD'
---
title: 快速开始
summary: 如何使用 Gold 平台蓝图。
---

# 快速开始

本网站基于 **Gold 平台**标准蓝图构建。

## 你将获得

- Next.js App Router（`src/`）
- 管理后台（Cookie 鉴权）
- 大文件签名上传/下载脚手架
- 双语路由（`/en`、`/zh`）

## 下一步

1. 在 `content/docs/en` 和 `content/docs/zh` 中添加文档
2. 从页面链接这些文档
3. 通过 GitHub → Netlify 部署
MD

echo "==> Writing docs library..."
mkdir -p src/lib
cat > src/lib/docs.ts <<'TS'
import fs from "node:fs";
import path from "node:path";
import { marked } from "marked";
import type { Lang } from "@/lib/i18n";

type Frontmatter = { [k: string]: string };

function parseFrontmatter(raw: string): { fm: Frontmatter; body: string } {
  // Very small frontmatter parser: expects YAML-ish `---` blocks with `key: value`
  if (!raw.startsWith("---\n")) return { fm: {}, body: raw };
  const end = raw.indexOf("\n---\n", 4);
  if (end === -1) return { fm: {}, body: raw };

  const block = raw.slice(4, end).trim();
  const body = raw.slice(end + "\n---\n".length);

  const fm: Frontmatter = {};
  for (const line of block.split("\n")) {
    const i = line.indexOf(":");
    if (i === -1) continue;
    const k = line.slice(0, i).trim();
    const v = line.slice(i + 1).trim();
    if (k) fm[k] = v;
  }
  return { fm, body };
}

function docsDir(lang: Lang) {
  return path.join(process.cwd(), "content", "docs", lang);
}

export function listDocSlugs(lang: Lang) {
  const dir = docsDir(lang);
  if (!fs.existsSync(dir)) return [];
  return fs
    .readdirSync(dir)
    .filter((f) => f.endsWith(".md"))
    .map((f) => f.replace(/\.md$/, ""))
    .sort();
}

export function loadDoc(lang: Lang, slug: string) {
  const file = path.join(docsDir(lang), `${slug}.md`);
  if (!fs.existsSync(file)) return null;

  const raw = fs.readFileSync(file, "utf8");
  const { fm, body } = parseFrontmatter(raw);

  marked.setOptions({
    gfm: true,
    breaks: false,
  });

  const html = marked.parse(body) as string;

  return {
    slug,
    title: fm.title || slug,
    summary: fm.summary || "",
    html,
  };
}
TS

echo "==> Writing docs index + doc page routes..."
mkdir -p "src/app/[lang]/docs" "src/app/[lang]/docs/[slug]"

cat > "src/app/[lang]/docs/page.tsx" <<'TSX'
import { normalizeLang, t } from "@/lib/i18n";
import { listDocSlugs, loadDoc } from "@/lib/docs";

export default async function DocsIndex({
  params,
}: {
  params: Promise<{ lang: string }>;
}) {
  const { lang: raw } = await params;
  const lang = normalizeLang(raw);
  const strings = t(lang);

  const slugs = listDocSlugs(lang);
  const docs = slugs
    .map((s) => loadDoc(lang, s))
    .filter(Boolean) as { slug: string; title: string; summary: string }[];

  return (
    <main className="space-y-6">
      <h1 className="text-3xl font-bold">{strings.title} Docs</h1>
      <p className="opacity-70">
        Repository-backed docs. Add Markdown under <code>content/docs/{lang}</code>.
      </p>

      <ul className="space-y-3">
        {docs.map((d) => (
          <li key={d.slug} className="rounded border p-4">
            <a className="text-lg font-semibold underline" href={`/${lang}/docs/${d.slug}`}>
              {d.title}
            </a>
            {d.summary && <div className="text-sm opacity-70 mt-1">{d.summary}</div>}
          </li>
        ))}
        {docs.length === 0 && (
          <li className="opacity-70">No docs found yet.</li>
        )}
      </ul>
    </main>
  );
}
TSX

cat > "src/app/[lang]/docs/[slug]/page.tsx" <<'TSX'
import { notFound } from "next/navigation";
import { normalizeLang } from "@/lib/i18n";
import { loadDoc } from "@/lib/docs";

export default async function DocPage({
  params,
}: {
  params: Promise<{ lang: string; slug: string }>;
}) {
  const { lang: rawLang, slug } = await params;
  const lang = normalizeLang(rawLang);

  const doc = loadDoc(lang, slug);
  if (!doc) return notFound();

  return (
    <main className="space-y-6">
      <div className="space-y-1">
        <h1 className="text-3xl font-bold">{doc.title}</h1>
        {doc.summary && <p className="opacity-70">{doc.summary}</p>}
      </div>

      <article
        className="prose max-w-none"
        dangerouslySetInnerHTML={{ __html: doc.html }}
      />

      <div className="pt-6">
        <a className="underline" href={`/${lang}/docs`}>← Back to docs</a>
      </div>
    </main>
  );
}
TSX

echo "==> Linking docs from the lang layout nav..."
# Insert Docs link in the nav if not already present
perl -0pi -e 's@(</nav>)@  <a className="underline" href={`/${lang}/docs`}>Docs</a>\n        $1@ if $_ !~ /href=`\/\$\{lang\}\/docs`/s' "src/app/[lang]/layout.tsx" || true

echo
echo "==> Done. Next: npm run dev and visit /en/docs and /zh/docs"
