# 部署（Netlify）

## 必要条件
- GitHub 仓库连接到 Netlify
- 固定 Node 22（`.nvmrc` + Netlify 环境变量 `NODE_VERSION=22`）

## 部署流程
- 推送到 `main` → Netlify 构建 → 发布

## 项目环境变量
- `ADMIN_TOKEN`（密钥）
- `NODE_VERSION=22`
- 未来任何服务密钥都放在这里

## 排查
- 查看 Netlify deploy log
- 本地运行 `npm run build` 复现

