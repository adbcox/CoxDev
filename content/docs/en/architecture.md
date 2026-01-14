---
title: Architecture & Operating Playbook
slug: architecture
---

# Gold Netlify Next Blueprint — Requirements & Operating Playbook

Repository: `adbcox/gold-netlify-next`  
Target: repeatable, enterprise-grade Netlify deployments (Next.js App Router)  
Date: January 2026

## Purpose

- Define a repeatable, low-friction blueprint to deploy multiple marketing/information sites on Netlify using Next.js App Router + Tailwind.
- Minimize version-mismatch issues (Node/Next/TypeScript) and prevent recurring regressions via guardrails + idempotent scripts.
- Support multilingual (EN/ZH) content, China-compatible assets, and admin-only utilities (docs, exports, uploads).

## Scope

- In scope: Next.js App Router (`src/app`), Tailwind baseline, repo-backed docs pipeline (`/en/docs`, `/zh/docs`), admin gate, CSV export API, signed URL scaffolding, SEO baseline, Netlify config + env import workflow.
- Optional modules: AI Gateway integration (disabled by default), CMS integration, advanced auth.
- Out of scope for now: payments/e-commerce, realtime features.

## Core Architecture

- **App Router** lives in `src/app` (avoid root-level `app/`).
- **Admin**: `/admin/*` routes cookie-gated; admin APIs under `/api/admin/*` protected.
- **Docs**: repo-backed markdown under `content/docs/{en,zh}` rendered at:
  - `/[lang]/docs`
  - `/[lang]/docs/[slug]`
- **Exports**: `/api/export/csv` returns downloadable CSV (admin-protected unless explicitly made public).
- **Uploads/Downloads scaffold**:
  - `/api/admin/docs/sign-upload`
  - `/api/admin/docs/sign-download`
    using S3-compatible storage (China-capable via configurable endpoint).

## Operational Guardrails

- Node pinned to **22.x** (`package.json engines`) and **NODE_VERSION=22** in Netlify env.
- Build guard: `npm run verify` runs before `next build` to catch known regressions early.
- Scripts must be **idempotent**: `scripts/apply-*.sh` should patch files rather than overwriting them with stale options.
- Never commit secrets; use Netlify env template + CLI to set secrets per-site.

## Netlify Deployment Model

- Recommended: **one repo per site** when layouts/content diverge substantially. Reuse blueprint by templating/copying this repo.
- GitHub = code source of truth; Netlify = deployment runtime.
- Env vars imported via Netlify CLI (`netlify env:import`) from a template, then secrets overwritten per-site.

## New Site Checklist (Fast Path)

1. Create new repo from blueprint (GitHub template or clone/copy).
2. Install deps + run locally: `npm install && npm run dev`
3. Link to Netlify: `netlify link` (or `netlify sites:create` then link)
4. Import env: `netlify env:import netlify.env.template`
5. Generate ADMIN token:
   - `openssl rand -hex 32`
   - `netlify env:set ADMIN_TOKEN "..." --force`
6. Push `main` → Netlify builds.
   - If Netlify behaves oddly: **Clear cache and deploy**.

## Multilingual (EN/ZH)

- Route-based language selection: `/en` and `/zh`.
- Docs mirrored under `content/docs/en` and `content/docs/zh`.
- Self-host Chinese-capable fonts in `/public/fonts` + CSS (no Google Fonts).
- China compatibility: avoid blocked third-party resources; prefer self-hosted assets.

## China-Compatible File Sharing / Storage

- S3-compatible storage with configurable endpoint:
  - `S3_ENDPOINT`, `S3_BUCKET`, `S3_ACCESS_KEY_ID`, `S3_SECRET_ACCESS_KEY`, `S3_REGION`, `S3_FORCE_PATH_STYLE`
- Signed URL pattern for large docs:
  - server issues short-lived presigned URLs
  - browser uploads/downloads directly to object storage

## SEO Baseline

- `src/app/robots.ts` and `src/app/sitemap.ts`
- Metadata defaults in `src/app/layout.tsx`
- `SITE_URL` set per site for canonical URLs

## Admin Security Baseline

- Token login → secure cookie → protect `/admin/*` and `/api/admin/*`.
- Protect `/api/export/*` unless intentionally public.
- Recommended add-ons: rate limit login; cookie flags HttpOnly/Secure/SameSite; short expiry.

## Known Failure Modes & Fixes

- TS failures from third-party typings churn (e.g., marked options):
  - avoid brittle option keys
  - patch generator scripts so they can’t reintroduce removed keys
- Routes 404 locally:
  - ensure App Router is in `src/app`
  - ensure no stray root `app/`
- Wrong Node on Netlify:
  - confirm `NODE_VERSION=22` + engines
  - clear Netlify cache if needed

## Environment Variables (Template)

- `SITE_URL=https://<site>.netlify.app`
- `ADMIN_TOKEN=<long random token>`
- `NODE_VERSION=22`
- `AI_ENABLED=false`
- `S3_ENABLED=false`
- `OPENAI_API_KEY=` (blank unless enabled)
- `S3_*` blank unless `S3_ENABLED=true`

## What’s Next (Recommended Upgrades)

- Netlify security headers in `netlify.toml` (HSTS, CSP, Referrer-Policy, etc.)
- Sanitize rendered docs HTML (safety hardening)
- Resolve middleware→proxy deprecation when ready (future-proof)
- Tailwind token layer (design tokens) to reduce layout friction across sites
