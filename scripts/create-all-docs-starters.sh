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

# --- EN docs ---
create_if_missing "$ROOT/content/docs/en/index.md" \
"# Documentation

Welcome to the Gold Platform documentation.

## Start here
- [Getting Started](/en/docs/getting-started)
- [Architecture](/en/docs/architecture)
- [Deployment (Netlify)](/en/docs/deployment)
- [Admin Area](/en/docs/admin)
- [Docs Authoring](/en/docs/docs-authoring)
- [Data Exports (CSV/Excel)](/en/docs/data-exports)
- [China Compatibility](/en/docs/china-compat)
- [Troubleshooting](/en/docs/troubleshooting)
"

create_if_missing "$ROOT/content/docs/en/getting-started.md" \
"# Getting Started

This site is built from the Gold Platform blueprint.

## What you get
- Next.js App Router (src/)
- Admin area (cookie auth)
- Repo-backed docs (EN/ZH)
- CSV export endpoint scaffold
- China-friendly baseline choices

## Local dev
\`\`\`bash
npm install
npm run dev
\`\`\`

## Key URLs
- \`/en\` and \`/zh\` for language routes
- \`/en/docs\` and \`/zh/docs\` for documentation
- \`/admin/login\` for admin access
"

create_if_missing "$ROOT/content/docs/en/architecture.md" \
"# Architecture

## Core decisions
- Next.js App Router in \`src/app\`
- Netlify for CI/CD and hosting
- Minimal dependencies for stability

## Routing
- Public: \`/en\`, \`/zh\`
- Docs: \`/en/docs/*\`, \`/zh/docs/*\`
- Admin: \`/admin/*\` (protected)

## Security baseline
- Admin area protected by cookie gate
- Avoid putting secrets in client-side code
- Keep env vars in Netlify UI (and \`.env.local\` for local dev)
"

create_if_missing "$ROOT/content/docs/en/deployment.md" \
"# Deployment (Netlify)

## Requirements
- Repo connected to Netlify
- Node 22 pinned (via \`.nvmrc\` + Netlify env \`NODE_VERSION=22\`)

## Deploy flow
- Push to \`main\` → Netlify build → deploy

## Environment variables (project)
- \`ADMIN_TOKEN\` (secret)
- \`NODE_VERSION=22\`
- Any future service credentials should live here

## Debugging
- Check Netlify deploy logs
- Run \`npm run build\` locally to reproduce
"

create_if_missing "$ROOT/content/docs/en/admin.md" \
"# Admin Area

## Login
- Visit \`/admin/login\`
- Enter \`ADMIN_TOKEN\`
- Cookie is set and then admin pages are accessible

## Protected routes
- Admin UI pages under \`/admin/*\`
- Admin APIs under \`/api/admin/*\`

## Best practice
- Keep admin features small and reliable
- Prefer explicit tools (export, upload, docs) over complex automation
"

create_if_missing "$ROOT/content/docs/en/docs-authoring.md" \
"# Docs Authoring

Docs are plain Markdown stored in:
- \`content/docs/en\`
- \`content/docs/zh\`

## Adding a new doc
1) Create:
- \`content/docs/en/<slug>.md\`
- \`content/docs/zh/<slug>.md\`

2) Link it from \`index.md\`

## Rules
- Keep filenames lowercase, hyphen-separated
- Keep EN and ZH slugs aligned
"

create_if_missing "$ROOT/content/docs/en/data-exports.md" \
"# Data Exports (CSV/Excel)

## CSV baseline
- Example CSV endpoint exists under \`/api/export/csv\`

## Next step
- Add authenticated export endpoints under \`/api/admin/exports/*\`
- Use server-side generation for:
  - CSV
  - Excel (.xlsx)

## Notes for China
- Prefer UTF-8 CSV with BOM if needed by Excel users
- Keep file downloads behind signed URLs when documents are large
"

create_if_missing "$ROOT/content/docs/en/china-compat.md" \
"# China Compatibility

## Core principles
- Avoid Google-hosted dependencies (fonts, analytics, maps)
- Self-host fonts in \`public/fonts\`
- Prefer region-neutral CDNs or self-hosting

## Documents
- Use signed URLs for upload/download
- Consider a China-accessible storage provider when needed

## Testing
- Run a 'blocked services' checklist before launch:
  - Google Fonts
  - Google Analytics
  - YouTube embeds
  - reCAPTCHA
"

create_if_missing "$ROOT/content/docs/en/troubleshooting.md" \
"# Troubleshooting

## Common
- Node version mismatch → confirm Node 22 locally and in Netlify env
- 404 routes → ensure App Router is in \`src/app\`, not root \`app/\`
- Admin redirect loops → check middleware/proxy rules

## Debug commands
\`\`\`bash
node -v
npm -v
npm run build
\`\`\`
"

# --- ZH docs ---
create_if_missing "$ROOT/content/docs/zh/index.md" \
"# 文档

欢迎使用 Gold Platform 文档。

## 从这里开始
- [入门指南](/zh/docs/getting-started)
- [架构](/zh/docs/architecture)
- [部署（Netlify）](/zh/docs/deployment)
- [管理后台](/zh/docs/admin)
- [文档编写](/zh/docs/docs-authoring)
- [数据导出（CSV/Excel）](/zh/docs/data-exports)
- [中国可用性](/zh/docs/china-compat)
- [故障排查](/zh/docs/troubleshooting)
"

create_if_missing "$ROOT/content/docs/zh/getting-started.md" \
"# 入门指南

本网站基于 Gold Platform 蓝图构建。

## 你将获得
- Next.js App Router（src/）
- 管理后台（cookie 登录）
- 仓库内 Markdown 文档（中英双语）
- CSV 导出接口脚手架
- 面向中国访问的基础选择

## 本地开发
\`\`\`bash
npm install
npm run dev
\`\`\`

## 重要路径
- \`/en\` 与 \`/zh\` 语言路由
- \`/en/docs\` 与 \`/zh/docs\` 文档
- \`/admin/login\` 管理后台登录
"

create_if_missing "$ROOT/content/docs/zh/architecture.md" \
"# 架构

## 核心决策
- Next.js App Router 位于 \`src/app\`
- Netlify 负责 CI/CD 与托管
- 尽量减少依赖以提升稳定性

## 路由
- 公共页面：\`/en\`, \`/zh\`
- 文档：\`/en/docs/*\`, \`/zh/docs/*\`
- 管理后台：\`/admin/*\`（受保护）

## 安全基线
- 管理后台使用 cookie gate
- 任何密钥不要放到前端代码
- 环境变量放在 Netlify UI（本地用 \`.env.local\`）
"

create_if_missing "$ROOT/content/docs/zh/deployment.md" \
"# 部署（Netlify）

## 必要条件
- GitHub 仓库连接到 Netlify
- 固定 Node 22（\`.nvmrc\` + Netlify 环境变量 \`NODE_VERSION=22\`）

## 部署流程
- 推送到 \`main\` → Netlify 构建 → 发布

## 项目环境变量
- \`ADMIN_TOKEN\`（密钥）
- \`NODE_VERSION=22\`
- 未来任何服务密钥都放在这里

## 排查
- 查看 Netlify deploy log
- 本地运行 \`npm run build\` 复现
"

create_if_missing "$ROOT/content/docs/zh/admin.md" \
"# 管理后台

## 登录
- 访问 \`/admin/login\`
- 输入 \`ADMIN_TOKEN\`
- 设置 cookie 后即可访问后台

## 受保护的路径
- 后台页面：\`/admin/*\`
- 后台 API：\`/api/admin/*\`

## 建议
- 后台功能保持小而可靠
- 优先做“导出/上传/文档”类工具，避免复杂自动化
"

create_if_missing "$ROOT/content/docs/zh/docs-authoring.md" \
"# 文档编写

文档是纯 Markdown，存放在：
- \`content/docs/en\`
- \`content/docs/zh\`

## 新增文档
1) 创建：
- \`content/docs/en/<slug>.md\`
- \`content/docs/zh/<slug>.md\`

2) 在 \`index.md\` 中添加链接

## 规则
- 文件名小写 + 连字符
- 中英文 slug 尽量一致
"

create_if_missing "$ROOT/content/docs/zh/data-exports.md" \
"# 数据导出（CSV/Excel）

## CSV 基线
- 示例 CSV 接口：\`/api/export/csv\`

## 下一步
- 在 \`/api/admin/exports/*\` 下新增受保护导出接口
- 服务端生成：
  - CSV
  - Excel（.xlsx）

## 中国相关
- Excel 用户可能需要 UTF-8 BOM
- 大文件建议用签名 URL 下载
"

create_if_missing "$ROOT/content/docs/zh/china-compat.md" \
"# 中国可用性

## 原则
- 避免依赖 Google 托管资源（字体、分析、地图）
- 字体自托管（\`public/fonts\`）
- 优先使用中立 CDN 或自托管

## 文档
- 上传/下载使用签名 URL
- 如有需要，选择中国可访问的存储服务

## 检查清单
- Google Fonts
- Google Analytics
- YouTube 嵌入
- reCAPTCHA
"

create_if_missing "$ROOT/content/docs/zh/troubleshooting.md" \
"# 故障排查

## 常见问题
- Node 版本不一致 → 本地与 Netlify 都要 Node 22
- 路由 404 → App Router 必须在 \`src/app\`，不能在根目录 \`app/\`
- 管理后台跳转循环 → 检查 proxy/middleware 规则

## 调试命令
\`\`\`bash
node -v
npm -v
npm run build
\`\`\`
"

echo
echo "Done."
echo "Created any missing starter docs under:"
echo "  content/docs/en"
echo "  content/docs/zh"
echo
echo "Next (local):"
echo "  http://localhost:3003/en/docs"
echo "  http://localhost:3003/zh/docs"
