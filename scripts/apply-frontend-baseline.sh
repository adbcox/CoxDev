#!/usr/bin/env bash
set -euo pipefail

echo "==> Installing baseline deps..."
npm i clsx tailwind-merge class-variance-authority lucide-react zod
npm i -D prettier prettier-plugin-tailwindcss lint-staged husky

echo "==> Writing cn() utility..."
mkdir -p src/lib
cat > src/lib/cn.ts <<'TS'
import { clsx, type ClassValue } from "clsx";
import { twMerge } from "tailwind-merge";

export function cn(...inputs: ClassValue[]) {
  return twMerge(clsx(inputs));
}
TS

echo "==> Writing minimal optional UI primitives..."
mkdir -p src/components/ui

cat > src/components/ui/container.tsx <<'TSX'
import type { HTMLAttributes } from "react";
import { cn } from "@/lib/cn";

export function Container({ className, ...props }: HTMLAttributes<HTMLDivElement>) {
  return (
    <div className={cn("mx-auto w-full max-w-6xl px-4 sm:px-6 lg:px-8", className)} {...props} />
  );
}
TSX

cat > src/components/ui/stack.tsx <<'TSX'
import type { HTMLAttributes } from "react";
import { cn } from "@/lib/cn";

export function Stack({ className, ...props }: HTMLAttributes<HTMLDivElement>) {
  return <div className={cn("flex flex-col gap-6", className)} {...props} />;
}
TSX

cat > src/components/ui/page-header.tsx <<'TSX'
import type { ReactNode } from "react";
import { cn } from "@/lib/cn";
import { Container } from "@/components/ui/container";

export function PageHeader({
  left,
  center,
  right,
  className,
}: {
  left?: ReactNode;
  center?: ReactNode;
  right?: ReactNode;
  className?: string;
}) {
  return (
    <header className={cn("border-b", className)}>
      <Container className="py-4">
        <div className="grid grid-cols-3 items-center gap-3">
          <div className="min-w-0">{left}</div>
          <div className="min-w-0 text-center">{center}</div>
          <div className="min-w-0 flex justify-end">{right}</div>
        </div>
      </Container>
    </header>
  );
}
TSX

echo "==> Writing env schema (server-side validation)..."
cat > src/lib/env.ts <<'TS'
import { z } from "zod";

const serverSchema = z.object({
  ADMIN_TOKEN: z.string().min(16),
  NODE_ENV: z.enum(["development", "test", "production"]).optional(),
});

export const env = serverSchema.parse({
  ADMIN_TOKEN: process.env.ADMIN_TOKEN,
  NODE_ENV: process.env.NODE_ENV,
});
TS

echo "==> Prettier + Tailwind class sorting..."
cat > .prettierrc.json <<'JSON'
{
  "semi": true,
  "singleQuote": false,
  "printWidth": 100,
  "plugins": ["prettier-plugin-tailwindcss"]
}
JSON

cat > .prettierignore <<'TXT'
.next
node_modules
netlify
dist
TXT

echo "==> Lint-staged + Husky..."
npx husky init >/dev/null 2>&1 || true
mkdir -p .husky
cat > .husky/pre-commit <<'SH'
#!/usr/bin/env sh
. "$(dirname -- "$0")/_/husky.sh"

npx lint-staged
SH
chmod +x .husky/pre-commit

node - <<'NODE'
const fs = require("fs");
const p = JSON.parse(fs.readFileSync("package.json", "utf8"));

p.scripts = p.scripts || {};
p.scripts.format = p.scripts.format || "prettier -w .";
p.scripts["lint:fix"] = p.scripts["lint:fix"] || "eslint . --fix";

p["lint-staged"] = p["lint-staged"] || {
  "*.{ts,tsx,js,jsx,md,mdx,json,css}": ["prettier -w"]
};

fs.writeFileSync("package.json", JSON.stringify(p, null, 2) + "\n");
console.log("Updated package.json scripts + lint-staged");
NODE

echo "==> GitHub Actions CI..."
mkdir -p .github/workflows
cat > .github/workflows/ci.yml <<'YML'
name: CI
on:
  push:
    branches: [ "main" ]
  pull_request:

jobs:
  build:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-node@v4
        with:
          node-version: "22"
          cache: "npm"
      - run: npm ci
      - run: npm run typecheck
      - run: npm run lint
      - run: npm run build
YML

echo
echo "==> Done."
echo "Next:"
echo "  rm -rf .next && npm run dev"
echo "  git add -A && git commit -m \"Frontend baseline: formatting + cn() + CI\" && git push"
