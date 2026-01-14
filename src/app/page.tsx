export default function HomePage() {
  return (
    <main className="mx-auto max-w-3xl p-8 space-y-6">
      <h1 className="text-3xl font-bold">
        Gold Platform
      </h1>

      <p className="text-lg opacity-80">
        Enterprise-grade AI-enabled web platform.
      </p>

      <ul className="list-disc pl-6 space-y-2">
        <li>Admin AI tools</li>
        <li>Multilingual content pipeline</li>
        <li>China-compatible delivery</li>
      </ul>

      <a
        href="/admin/login"
        className="inline-block rounded border px-4 py-2"
      >
        Admin Login
      </a>
    </main>
  );
}
