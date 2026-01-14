set -euo pipefail

echo "22" > .nvmrc

node - <<'NODE'
const fs = require("fs");
const pkg = JSON.parse(fs.readFileSync("package.json", "utf8"));
pkg.engines = { node: "22.x" };
pkg.scripts = pkg.scripts || {};
pkg.scripts.typecheck = "tsc -p tsconfig.json --noEmit";
pkg.scripts["china:check"] = "node scripts_china_check.js";
fs.writeFileSync("package.json", JSON.stringify(pkg, null, 2) + "\n");
NODE

npm i -D @netlify/plugin-nextjs
npm i @aws-sdk/client-s3 @aws-sdk/s3-request-presigner

mkdir -p src/lib src/i18n/messages src/styles public/fonts \
  app/api/ai/translate app/api/ai/suggest app/api/export/csv \
  app/api/docs/sign-upload app/api/docs/sign-download \
  app/admin/ai app/admin/docs docs .github/workflows

cat > .env.example <<'EENV'
ADMIN_TOKEN=change-me-long-random
AI_MODEL=gpt-4o-mini
RATE_LIMIT_RPM=60

DOCS_S3_ENDPOINT=
DOCS_S3_REGION=us-east-1
DOCS_S3_BUCKET=
DOCS_S3_ACCESS_KEY_ID=
DOCS_S3_SECRET_ACCESS_KEY=
DOCS_MAX_UPLOAD_BYTES=104857600
DOCS_SIGNED_URL_TTL_SECONDS=300
EENV

cat > src/styles/fonts.css <<'ECSS'
@font-face{font-family:"Noto Sans SC";src:url("/fonts/NotoSansSC-Regular.woff2") format("woff2");font-weight:400;font-style:normal;font-display:swap}
@font-face{font-family:"Noto Sans SC";src:url("/fonts/NotoSansSC-Medium.woff2") format("woff2");font-weight:500;font-style:normal;font-display:swap}
@font-face{font-family:"Noto Sans SC";src:url("/fonts/NotoSansSC-SemiBold.woff2") format("woff2");font-weight:600;font-style:normal;font-display:swap}
@font-face{font-family:"Noto Sans SC";src:url("/fonts/NotoSansSC-Bold.woff2") format("woff2");font-weight:700;font-style:normal;font-display:swap}
:root{--font-sans:"Noto Sans SC",system-ui,-apple-system,Segoe UI,Roboto,Helvetica,Arial,"Apple Color Emoji","Segoe UI Emoji"}
html,body{font-family:var(--font-sans)}
ECSS

node - <<'NODE'
const fs = require("fs");
const p = "app/layout.tsx";
let s = fs.readFileSync(p, "utf8");
if (!s.includes('src/styles/fonts.css')) {
  s = s.replace('import "./globals.css";', 'import "./globals.css";\nimport "@/src/styles/fonts.css";');
}
fs.writeFileSync(p, s);
NODE

cat > scripts_china_check.js <<'EJS'
const fs = require("fs");
const path = require("path");
const blocked = ["fonts.googleapis.com","fonts.gstatic.com","googletagmanager.com","google-analytics.com"];
function walk(dir,out=[]){for(const ent of fs.readdirSync(dir,{withFileTypes:true})){const p=path.join(dir,ent.name);if(ent.isDirectory()){if(["node_modules",".next",".git"].includes(ent.name))continue;walk(p,out);}else{if(!/\.(ts|tsx|js|jsx|json|css|md|toml)$/.test(ent.name))continue;out.push(p);}}return out;}
const files = walk(process.cwd());
let hits=[];
for(const f of files){const s=fs.readFileSync(f,"utf8");for(const dom of blocked) if(s.includes(dom)) hits.push({file:f,dom});}
if(hits.length){console.error("China-safety check failed. Blocked domains found:");for(const h of hits) console.error(`- ${h.dom} in ${h.file}`);process.exit(2);}
console.log("China-safety check passed.");
EJS

cat > netlify.toml <<'ETOML'
[build]
  command = "npm run build"
  publish = ".next"

[build.environment]
  NODE_VERSION = "22"
  NPM_FLAGS = "--prefer-offline --no-audit"

[[plugins]]
  package = "@netlify/plugin-nextjs"
ETOML

cat > .github/workflows/ci.yml <<'ECI'
name: CI
on:
  pull_request:
  push:
    branches: [main]
jobs:
  build:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-node@v4
        with:
          node-version: 22
          cache: npm
      - run: npm ci
      - run: npm run lint
      - run: npm run typecheck
      - run: npm run china:check
      - run: npm run build
ECI

cat > .github/dependabot.yml <<'EDEP'
version: 2
updates:
  - package-ecosystem: "npm"
    directory: "/"
    schedule:
      interval: "weekly"
EDEP

echo "Gold applied."
