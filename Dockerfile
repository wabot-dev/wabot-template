# 1. Build: every dependency (the build needs typescript and esbuild) and the
#    app bundled into dist/ — entry.js, plus dist/ui/ when there are islands.
FROM node:22-slim AS build
WORKDIR /app
COPY package*.json ./
RUN npm ci
COPY . .
RUN npm run build

# 2. Production dependencies only. The bundle already contains the framework and
#    almost every package; what it leaves out (pg, and anything listed in the
#    build's `external`) is loaded from here at runtime.
FROM node:22-slim AS deps
WORKDIR /app
COPY package*.json ./
RUN npm ci --omit=dev

# 3. Runtime: the bundle and production dependencies — no sources, no dev tools.
FROM node:22-slim
WORKDIR /app
ENV NODE_ENV=production \
    WABOT_BUNDLED=1 \
    PORT=3000 \
    DEBUG=wabot:*:error,wabot:*:warn,wabot:*:info
# package.json marks dist/entry.js as an ES module ("type": "module").
COPY package.json ./
COPY --from=deps /app/node_modules ./node_modules
COPY --from=build /app/dist ./dist
# Without DATABASE_URL the in-memory store keeps its state under .wabot/.
RUN mkdir .wabot && chown node:node .wabot
USER node
EXPOSE 3000
# node directly (not npm start), so SIGTERM reaches the app's graceful shutdown.
CMD ["node", "dist/entry.js"]
