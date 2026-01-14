import { normalizeLang, t } from "@/lib/i18n";
import { listDocSlugs, loadDoc } from "@/lib/docs";

export default async function DocsIndex({ params }: { params: Promise<{ lang: string }> }) {
  const { lang: raw } = await params;
  const lang = normalizeLang(raw);
  const strings = t(lang);

  const slugs = listDocSlugs(lang);
  const docs = slugs.map((s) => loadDoc(lang, s)).filter(Boolean) as {
    slug: string;
    title: string;
    summary: string;
  }[];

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
            {d.summary && <div className="mt-1 text-sm opacity-70">{d.summary}</div>}
          </li>
        ))}
        {docs.length === 0 && <li className="opacity-70">No docs found yet.</li>}
      </ul>
    </main>
  );
}
