# Troubleshooting

## Common
- Node version mismatch → confirm Node 22 locally and in Netlify env
- 404 routes → ensure App Router is in `src/app`, not root `app/`
- Admin redirect loops → check middleware/proxy rules

## Debug commands
```bash
node -v
npm -v
npm run build
```

