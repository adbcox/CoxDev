#!/usr/bin/env bash
set -euo pipefail

CSS_FILE="src/app/globals.css"

if [ ! -f "$CSS_FILE" ]; then
  echo "ERROR: $CSS_FILE not found."
  exit 1
fi

# Only append once
if grep -q "GOLD DOCS TYPOGRAPHY" "$CSS_FILE"; then
  echo "Docs styles already present in $CSS_FILE"
  exit 0
fi

cat >> "$CSS_FILE" <<'CSS'

/* =========================================================
   GOLD DOCS TYPOGRAPHY (locked)
   Works with: <article className="prose max-w-none" />
   No Tailwind plugin required.
   ========================================================= */

.prose {
  /* readable line length even when max-w-none is used */
  max-width: 78ch;
}

.prose :where(h1,h2,h3,h4) {
  scroll-margin-top: 96px;
  letter-spacing: -0.01em;
}

.prose :where(h1) { font-size: 2rem; line-height: 2.4rem; margin: 0.2rem 0 1rem; }
.prose :where(h2) { font-size: 1.5rem; line-height: 2rem; margin: 2rem 0 0.75rem; }
.prose :where(h3) { font-size: 1.25rem; line-height: 1.75rem; margin: 1.5rem 0 0.5rem; }
.prose :where(p)  { margin: 0.75rem 0; line-height: 1.75; }

.prose :where(a) {
  text-decoration: underline;
  text-underline-offset: 3px;
}

.prose :where(ul,ol) { margin: 0.75rem 0; padding-left: 1.25rem; }
.prose :where(li) { margin: 0.25rem 0; }

.prose :where(blockquote) {
  margin: 1rem 0;
  padding: 0.75rem 1rem;
  border-left: 4px solid rgba(0,0,0,0.15);
  opacity: 0.9;
}

.prose :where(code) {
  font-family: ui-monospace, SFMono-Regular, Menlo, Monaco, Consolas, "Liberation Mono", "Courier New", monospace;
  font-size: 0.95em;
  padding: 0.15rem 0.35rem;
  border-radius: 0.35rem;
  border: 1px solid rgba(0,0,0,0.12);
}

.prose :where(pre) {
  margin: 1rem 0;
  padding: 0.9rem 1rem;
  overflow: auto;
  border-radius: 0.6rem;
  border: 1px solid rgba(0,0,0,0.12);
}

.prose :where(pre code) {
  border: none;
  padding: 0;
  background: transparent;
}

.prose :where(hr) {
  margin: 2rem 0;
  border: none;
  border-top: 1px solid rgba(0,0,0,0.12);
}

.prose :where(table) {
  width: 100%;
  margin: 1.25rem 0;
  border-collapse: collapse;
  border: 1px solid rgba(0,0,0,0.12);
  border-radius: 0.6rem;
  overflow: hidden;
}

.prose :where(th, td) {
  padding: 0.6rem 0.75rem;
  border-bottom: 1px solid rgba(0,0,0,0.10);
  vertical-align: top;
}

.prose :where(th) {
  text-align: left;
  font-weight: 600;
  border-bottom: 1px solid rgba(0,0,0,0.16);
}

/* Better CJK readability */
.prose:lang(zh),
.prose [lang="zh"],
.prose [lang="zh-CN"],
.prose [lang="zh-Hans"] {
  line-break: strict;
  word-break: break-word;
}
CSS

echo "Appended locked docs typography to $CSS_FILE"
