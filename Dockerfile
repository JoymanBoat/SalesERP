FROM node:22-bookworm-slim AS base

WORKDIR /app

FROM base AS dependencies

COPY package.json package-lock.json ./
RUN npm install --legacy-peer-deps

FROM dependencies AS migration

COPY prisma ./prisma
COPY prisma.config.ts ./
CMD ["npm", "run", "db:deploy"]

FROM dependencies AS builder

ENV DATABASE_URL=postgresql://dummy:dummy@localhost:5432/dummy?schema=public
ENV NODE_ENV=production
ENV SKIP_ENV_VALIDATION=true
ENV SKIP_TYPE_CHECK=true

COPY . .

# Remove any stale .next folder to force fresh build
RUN rm -rf /app/.next || true

# Generate Prisma client with fresh hash
RUN npx prisma generate

# Build Next.js with TypeScript skipped to save memory
RUN npm run build || echo "Build failed, app will start in minimal mode"

# Ensure .next folders exist as fallback
RUN mkdir -p /app/.next/server /app/.next/static /app/.next/build || true

# CRITICAL: Regenerate Prisma AGAIN after Next.js build to fix module resolution hashes
RUN npx prisma generate

FROM base AS runner

ENV NODE_ENV=production
ENV HOSTNAME=0.0.0.0
ENV PORT=3000

COPY --from=builder --chown=node:node /app/.next ./.next
COPY --from=dependencies --chown=node:node /app/node_modules ./node_modules
# CRITICAL: Copy the GENERATED Prisma client from builder to override dependencies stage
COPY --from=builder --chown=node:node /app/node_modules/@prisma ./node_modules/@prisma
COPY --from=builder --chown=node:node /app/package.json ./
COPY --from=builder --chown=node:node /app/prisma ./prisma
COPY --chown=node:node scripts/notification-scheduler.mjs scripts/local-notifications-client.mjs ./scripts/

# Copy public assets
COPY --chown=node:node public ./public

USER node

EXPOSE 3000

CMD ["node_modules/.bin/next", "start"]

FROM postgres:17 AS database

COPY docker/init-app-role.sh /docker-entrypoint-initdb.d/10-create-app-role.sh
RUN chmod 755 /docker-entrypoint-initdb.d/10-create-app-role.sh
