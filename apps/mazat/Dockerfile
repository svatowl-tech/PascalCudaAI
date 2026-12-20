# mazat — Anime-style 3D character editor (VRM 1.0) for games.
# Pure static web app: the 3D editor and asset library are baked at build time
# and served by nginx. No GPU, no backend — runs on any arch (amd64/arm64).
#
# Source: https://github.com/maravillalabs/mazat (MIT)
# Pinned commit 235ef9f24057759fb42347df7ea4d60bb1aef7cd = v1.0.2

# ---------- Build stage ----------
FROM node:24.11.1-bookworm-slim AS build

# Build tools needed by some native deps
RUN apt-get update && apt-get install -y --no-install-recommends \
    git ca-certificates python3 make g++ \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

# Clone the pinned source (shallow, exact commit)
RUN git init -q \
    && git remote add origin https://github.com/maravillalabs/mazat.git \
    && git fetch -q --depth 1 origin 235ef9f24057759fb42347df7ea4d60bb1aef7cd \
    && git checkout -q FETCH_HEAD

# Install deps and build the static site into site/dist
RUN npm ci \
    && npm run build

# The site is served from site/dist
RUN ls -la site/dist

# ---------- Serve stage ----------
FROM nginx:alpine

# Static site (base "./", so relative asset paths work from any dir)
COPY --from=build /app/site/dist /usr/share/nginx/html

# Minimal nginx config: serve static files with SPA-style fallback to index.html
COPY apps/mazat/nginx.conf /etc/nginx/conf.d/default.conf

EXPOSE 80

HEALTHCHECK --interval=30s --timeout=5s --start-period=15s --retries=3 \
  CMD wget -q -O /dev/null http://127.0.0.1/ || exit 1

CMD ["nginx", "-g", "daemon off;"]
