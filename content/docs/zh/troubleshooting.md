# 故障排查

## 常见问题
- Node 版本不一致 → 本地与 Netlify 都要 Node 22
- 路由 404 → App Router 必须在 `src/app`，不能在根目录 `app/`
- 管理后台跳转循环 → 检查 proxy/middleware 规则

## 调试命令
```bash
node -v
npm -v
npm run build
```

