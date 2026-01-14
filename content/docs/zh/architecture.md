---
title: 架构与运维手册
slug: architecture
---

# Gold Netlify Next 蓝图 — 需求与运维手册

仓库：`adbcox/gold-netlify-next`  
目标：可重复、企业级的 Netlify 部署（Next.js App Router）  
日期：2026年1月

## 目标

- 建立可重复、低摩擦的蓝图：使用 Next.js App Router + Tailwind 在 Netlify 上快速部署多个营销/信息站点。
- 最小化版本不匹配（Node/Next/TypeScript），通过防回归护栏与幂等脚本避免问题反复出现。
- 支持多语言（英文/中文）、中国可用的资源方案，以及仅管理员可用的工具（文档、导出、上传下载）。

## 范围

- 已包含：`src/app` App Router、Tailwind 基线、仓库内文档系统（`/en/docs`、`/zh/docs`）、管理端入口、CSV 导出接口、签名 URL 脚手架、SEO 基线、Netlify 配置与环境变量导入流程。
- 可选模块：AI（默认关闭）、CMS、增强认证。
- 暂不做：支付/电商、实时能力。

## 核心架构

- App Router 位于 `src/app`（避免根目录 `app/`）。
- 管理端：`/admin/*` 通过 cookie 授权；管理 API 位于 `/api/admin/*` 并受保护。
- 文档：`content/docs/{en,zh}` → `/[lang]/docs` 与 `/[lang]/docs/[slug]`
- 导出：`/api/export/csv` 下载 CSV（默认应受管理端保护，除非明确要公开）。
- 上传/下载脚手架：`/api/admin/docs/sign-upload`、`/api/admin/docs/sign-download`（S3 兼容 + 可配置中国可用 endpoint）。

## 运维护栏

- Node 固定为 **22.x**（`package.json engines` + Netlify 环境变量 `NODE_VERSION=22`）。
- 构建护栏：`npm run verify` 在 `next build` 前执行，提前发现回归。
- 幂等脚本：`scripts/apply-*.sh` 应以“补丁”方式修改文件，避免用旧配置覆盖导致回归。
- 密钥不入库：用 Netlify env 模板 + CLI 为每个站点设置。

## 新站点快速清单

1. 以蓝图创建新仓库（模板或复制）。
2. 本地：`npm install && npm run dev`
3. 绑定 Netlify：`netlify link`
4. 导入 env：`netlify env:import netlify.env.template`
5. 生成 ADMIN_TOKEN：
   - `openssl rand -hex 32`
   - `netlify env:set ADMIN_TOKEN "..." --force`
6. push `main` → Netlify 自动构建（异常可用“清缓存并部署”）。

## 中国可用与文件共享

- 使用 S3 兼容对象存储（可配置中国 endpoint）：
  - `S3_ENDPOINT`, `S3_BUCKET`, `S3_ACCESS_KEY_ID`, `S3_SECRET_ACCESS_KEY`, `S3_REGION`, `S3_FORCE_PATH_STYLE`
- 大文件走签名 URL：服务端签名 → 浏览器直传/直下对象存储。

## SEO 基线

- `robots` 与 `sitemap` 已内置（`src/app/robots.ts`、`src/app/sitemap.ts`）
- `SITE_URL` 用于 canonical URL

## 下一步建议

- 在 `netlify.toml` 加安全响应头（HSTS/CSP 等）
- 文档渲染输出做 HTML 安全净化
- 处理中间件/代理的未来兼容（按需迁移）
- Tailwind 设计 tokens 层，降低布局/样式摩擦
