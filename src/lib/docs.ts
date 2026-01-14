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
  } as any);

  const html = marked.parse(body) as string;

  return {
    slug,
    title: fm.title || slug,
    summary: fm.summary || "",
    html,
  };
}
