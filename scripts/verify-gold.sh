#!/usr/bin/env bash
set -euo pipefail

# Fail fast on known recurring regressions from generator scripts / marked typings drift.
if grep -RIn --exclude-dir=node_modules --exclude-dir=.next --exclude-dir=.git "headerIds:" src/lib/docs.ts >/dev/null 2>&1; then
  echo "❌ Regression: src/lib/docs.ts contains 'headerIds' (marked@17 typings break)."
  exit 1
fi

if grep -RIn --exclude-dir=node_modules --exclude-dir=.next --exclude-dir=.git "mangle:" src/lib/docs.ts >/dev/null 2>&1; then
  echo "❌ Regression: src/lib/docs.ts contains 'mangle' (marked@17 typings break)."
  exit 1
fi

echo "✅ verify-gold passed"
