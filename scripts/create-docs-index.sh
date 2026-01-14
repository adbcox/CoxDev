#!/usr/bin/env bash
set -euo pipefail

ROOT="$(pwd)"

mkdir -p "$ROOT/content/docs/en" "$ROOT/content/docs/zh"

create_if_missing () {
  local path="$1"
  local content="$2"

  if [ -f "$path" ]; then
    echo "SKIP (exists): $path"
  else
    printf "%s\n" "$content" > "$path"
    echo "CREATED: $path"
  fi
}

create_if_missing "$ROOT/content/docs/en/index.md" \
"# Documentation

Welcome to the Gold Platform documentation.

## Available guides
- [Getting Started](/en/docs/getting-started)
"

create_if_missing "$ROOT/content/docs/zh/index.md" \
"# 文档

欢迎使用 Gold Platform 文档。

## 可用指南
- [入门指南](/zh/docs/getting-started)
"

echo
echo "Done."
echo "Next: visit:"
echo "  http://localhost:3003/en/docs"
echo "  http://localhost:3003/zh/docs"
