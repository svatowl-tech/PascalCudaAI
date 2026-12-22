# Humanoit — open-source 3D character editor (body/face sculpting,
# strand-based hair grooming, garment design and animation).
# Upstream: https://github.com/azakhary/humanoit (MIT)
# No GPU, no backend: a static Vite SPA (output/web/) served by the
# upstream Node.js server (deploy/web.mjs) on port 8080.
# Baked at build time from a pinned commit; runs on any arch.

# ---- Stage 1: build the web bundle ---------------------------------------
FROM node:22-slim AS build
RUN apt-get update \
 && apt-get install -y --no-install-recommends git ca-certificates \
 && rm -rf /var/lib/apt/lists/*
WORKDIR /app
# Pin the source commit for reproducible builds (v1.2.x line).
RUN git init . \
 && git remote add origin https://github.com/azakhary/humanoit.git \
 && git fetch --depth 1 origin 7c9c8984a696cb7cc65d9bc0a5bf421b79cc6da4 \
 && git checkout FETCH_HEAD
RUN npm ci
# `web` mode emits a fully self-contained static bundle to output/web/
# (includes the optional Companion CLI bundle; no private assets needed).
RUN npm run build:web

# ---- Stage 2: runtime (mirrors upstream deploy/Dockerfile.web) -----------
FROM node:22-slim
WORKDIR /app
COPY --from=build /app/deploy/*.mjs ./deploy/
COPY --from=build /app/output/web/ ./output/web/
ENV HUMANOIT_WEB_HOST=0.0.0.0 PORT=8080
USER node
EXPOSE 8080
HEALTHCHECK --interval=30s --timeout=5s --retries=5 \
  CMD node -e "fetch('http://127.0.0.1:8080/').then(r=>{if(r.status!==200)process.exit(1)}).catch(()=>process.exit(1))" || exit 1
CMD ["node","deploy/web.mjs"]
