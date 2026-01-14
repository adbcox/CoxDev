import type { ReactNode } from "react";
import { normalizeLang, t } from "@/lib/i18n";

export default async function LangLayout({
  children,
  params,
}: {
  children: ReactNode;
  params: Promise<{ lang: string }>;
}) {
  const { lang: raw } = await params;
  const lang = normalizeLang(raw);
  const strings = t(lang);

  return (
    <div className="mx-auto max-w-4xl space-y-6 p-6">
      <header className="flex items-center justify-between">
        <div>
          <div className="text-xl font-semibold">{strings.title}</div>
          <div className="text-sm opacity-70">{strings.tagline}</div>
        </div>
        <nav className="flex gap-3 text-sm">
          <a className="underline" href="/en">
            EN
          </a>
          <a className="underline" href="/zh">
            中文
          </a>
          <a className="underline" href="/admin/login">
            Admin
          </a>
          <a className="underline" href={`//docs`}>
            Docs
          </a>
          <a className="underline" href={`//docs`}>
            Docs
          </a>
        </nav>
      </header>

      {children}
    </div>
  );
}
