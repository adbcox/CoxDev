import { normalizeLang, t } from "@/lib/i18n";

export default async function LangHome({ params }: { params: Promise<{ lang: string }> }) {
  const { lang: raw } = await params;
  const lang = normalizeLang(raw);
  const strings = t(lang);

  return (
    <main className="space-y-4">
      <h1 className="text-3xl font-bold">{strings.title}</h1>
      <p className="text-lg opacity-80">{strings.tagline}</p>

      <div className="flex gap-3">
        <a className="rounded border px-4 py-2" href="/admin/login">
          {strings.admin}
        </a>
      </div>
    </main>
  );
}
