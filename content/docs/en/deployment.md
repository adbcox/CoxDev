# Deployment (Netlify)

## Requirements
- Repo connected to Netlify
- Node 22 pinned (via `.nvmrc` + Netlify env `NODE_VERSION=22`)

## Deploy flow
- Push to `main` → Netlify build → deploy

## Environment variables (project)
- `ADMIN_TOKEN` (secret)
- `NODE_VERSION=22`
- Any future service credentials should live here

## Debugging
- Check Netlify deploy logs
- Run `npm run build` locally to reproduce

