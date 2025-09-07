# Minimal Dockerfile for development/demo
FROM node:18-alpine
WORKDIR /usr/src/app
COPY package.json pnpm-lock.yaml* ./
RUN npm install -g pnpm@8 || true
RUN pnpm install --frozen-lockfile || true
COPY . .
CMD ["pnpm", "start"]
