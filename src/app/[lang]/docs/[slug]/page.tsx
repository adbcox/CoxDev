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

      <article className="prose max-w-none" dangerouslySetInnerHTML={{ __html: doc.html }} />

      <div className="pt-6">
        <a className="underline" href={`/${lang}/docs`}>
          ← Back to docs
        </a>
      </div>
    </main>
  );
}
