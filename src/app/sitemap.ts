import type { MetadataRoute } from "next";
import fs from "node:fs";
import path from "node:path";

const siteUrl =
  process.env.SITE_URL ||
  process.env.NEXT_PUBLIC_SITE_URL ||
  "https://gold-netlify-next.netlify.app";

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
