#!/usr/bin/env bash
set -euo pipefail

echo "🎯 Creating Expense Tracker monorepo scaffold..."

# Root folders
mkdir -p docs/adr
mkdir -p infra
mkdir -p .github/workflows
mkdir -p packages/ui
mkdir -p packages/utils

# Apps (monorepo layout)
mkdir -p apps/api/src/{controllers,routes,services,models,middleware,utils}
mkdir -p apps/api/config
mkdir -p apps/api/tests

mkdir -p apps/web-frontend/src/{components,features,lib,routes,styles,assets,pages}
mkdir -p apps/web-frontend/public
# Create a components directory intentionally left with a placeholder folder (do not create the component file yet)
mkdir -p apps/web-frontend/src/components/ProjectModal

# Misc
touch README.md

echo "-- creating root package.json (pnpm workspace)"
echo '{
  "name": "expense-tracker-monorepo",
  "private": true,
  "version": "0.0.0",
  "packageManager": "pnpm@8",
  "workspaces": ["apps/*", "packages/*"],
  "scripts": {
    "dev:api": "pnpm --filter @apps/api dev",
    "dev:web": "pnpm --filter @apps/web-frontend dev",
    "build": "pnpm -w build",
    "lint": "pnpm -w lint"
  }
}' > package.json

echo "-- creating root tsconfig.json"
echo '{
  "compilerOptions": {
    "target": "ES2020",
    "module": "ESNext",
    "moduleResolution": "node",
    "lib": ["ES2020", "DOM"],
    "jsx": "react-jsx",
    "strict": true,
    "esModuleInterop": true,
    "skipLibCheck": true,
    "forceConsistentCasingInFileNames": true,
    "baseUrl": ".",
    "paths": {
      "@apps/*": ["apps/*/src"],
      "@packages/*": ["packages/*/src"]
    }
  },
  "include": ["apps/**/*", "packages/**/*", "docs/**/*"]
}' > tsconfig.json

echo "-- creating .gitignore"
echo 'node_modules
dist
build
.env
.env.*
.vscode
.DS_Store
coverage
coverage/**/*
*.log
.idea
/.turbo
.pnpm-store
' > .gitignore

# Root helper files
echo "# Monorepo README" > README.md
echo "# Example env file
# Copy to .env and fill appropriate values
" > .env.example

# -----------------------------
# API app
# -----------------------------

echo "-- scaffolding apps/api"
mkdir -p apps/api

echo '{
  "name": "@apps/api",
  "version": "0.1.0",
  "private": true,
  "main": "dist/index.js",
  "scripts": {
    "dev": "ts-node-dev --respawn --transpile-only src/index.ts",
    "build": "tsc -p tsconfig.json",
    "start": "node dist/index.js",
    "lint": "eslint \"src/**/*.{ts,js}\" --max-warnings=0"
  }
}' > apps/api/package.json

# API TypeScript config
echo '{
  "extends": "../../tsconfig.json",
  "compilerOptions": {
    "outDir": "dist",
    "rootDir": "src",
    "module": "CommonJS",
    "target": "ES2020"
  },
  "include": ["src"]
}' > apps/api/tsconfig.json

# Minimal Dockerfile for API (skeleton)
cat > apps/api/Dockerfile <<'DOCKER'
# Minimal Dockerfile for development/demo
FROM node:18-alpine
WORKDIR /usr/src/app
COPY package.json pnpm-lock.yaml* ./
RUN npm install -g pnpm@8 || true
RUN pnpm install --frozen-lockfile || true
COPY . .
CMD ["pnpm", "start"]
DOCKER

# API entrypoint
touch apps/api/src/index.ts
# Create placeholder files (empty) for obvious application boundaries
touch apps/api/src/controllers/.placeholder
touch apps/api/src/routes/.placeholder
touch apps/api/src/services/.placeholder
touch apps/api/src/models/.placeholder
touch apps/api/src/middleware/.placeholder
touch apps/api/src/utils/.placeholder

# -----------------------------
# Web frontend app
# -----------------------------

echo "-- scaffolding apps/web-frontend"
mkdir -p apps/web-frontend

echo '{
  "name": "@apps/web-frontend",
  "version": "0.1.0",
  "private": true,
  "scripts": {
    "dev": "vite",
    "build": "vite build",
    "preview": "vite preview",
    "lint": "eslint \"src/**/*.{ts,tsx}\" --max-warnings=0"
  }
}' > apps/web-frontend/package.json

# Web tsconfig
echo '{
  "extends": "../../tsconfig.json",
  "compilerOptions": {
    "jsx": "react-jsx",
    "baseUrl": "src"
  },
  "include": ["src"]
}' > apps/web-frontend/tsconfig.json

# Vite config (minimal)
cat > apps/web-frontend/vite.config.ts <<'VITE'
import { defineConfig } from 'vite'
import react from '@vitejs/plugin-react'

export default defineConfig({
  plugins: [react()],
  root: './',
  server: { port: 5173 }
})
VITE

# Tailwind + PostCSS skeleton configs
cat > apps/web-frontend/tailwind.config.cjs <<'TAILWIND'
module.exports = {
  content: ['./index.html', './src/**/*.{ts,tsx}'],
  theme: { extend: {} },
  plugins: []
}
TAILWIND

cat > apps/web-frontend/postcss.config.cjs <<'POSTCSS'
module.exports = {
  plugins: {
    tailwindcss: {},
    autoprefixer: {}
  }
}
POSTCSS

# Basic HTML + entry files
cat > apps/web-frontend/index.html <<'HTML'
<!doctype html>
<html>
  <head>
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <title>Expense Tracker</title>
  </head>
  <body>
    <div id="root"></div>
    <script type="module" src="/src/main.tsx"></script>
  </body>
</html>
HTML

# Touch entry points (minimal empty files)
touch apps/web-frontend/src/main.tsx
touch apps/web-frontend/src/App.tsx
touch apps/web-frontend/src/index.css

# Create example directories and placeholder files for later artifacts
mkdir -p apps/web-frontend/src/features/transactions
mkdir -p apps/web-frontend/src/features/budget
mkdir -p apps/web-frontend/src/lib
mkdir -p apps/web-frontend/src/components/ui

# Intentionally create the ProjectModal directory but DO NOT create the ProjectModal.tsx file yet
mkdir -p apps/web-frontend/src/components/ProjectModal

# -----------------------------
# Packages (shared libs) skeleton
# -----------------------------
mkdir -p packages/ui/src
touch packages/ui/package.json
cat > packages/ui/package.json <<'JSON'
{
  "name": "@packages/ui",
  "version": "0.1.0",
  "private": true,
  "main": "src/index.ts"
}
JSON

mkdir -p packages/utils/src
cat > packages/utils/package.json <<'JSON'
{
  "name": "@packages/utils",
  "version": "0.1.0",
  "private": true,
  "main": "src/index.ts"
}
JSON

# -----------------------------
# CI / Workflow skeleton
# -----------------------------
cat > .github/workflows/ci.yml <<'CI'
name: CI
on: [push, pull_request]

jobs:
  build:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - name: Setup Node
        uses: actions/setup-node@v4
        with:
          node-version: '18'
      - name: Install pnpm
        run: npm install -g pnpm@8
      - name: Install
        run: pnpm install
      - name: Lint
        run: pnpm -w lint || true
      - name: Run tests
        run: pnpm -w test || true
CI

# -----------------------------
# Infra placeholders
# -----------------------------
cat > infra/netlify.toml <<'NETLIFY'
[build]
  command = "pnpm -w build"
  publish = "apps/web-frontend/dist"
NETLIFY

# Health-check / example infra script
cat > infra/README.md <<'INFORD'
Infra folder for deployment helper scripts and manifests.
INFORD

# -----------------------------
# Final touches & summary
# -----------------------------

echo
echo "✅ Scaffold complete."
echo "Created: apps/api, apps/web-frontend, packages/*, docs/adr, infra, .github/workflows"
echo

echo "Next steps (suggested):"
echo "  1. cd into apps/web-frontend and run: pnpm install && pnpm dev"
echo "  2. cd into apps/api and install dependencies and start the dev server"

echo "(This script created directories and placeholder files. It intentionally left feature files like ProjectModal.tsx uncreated so you can implement them where you prefer.)"
