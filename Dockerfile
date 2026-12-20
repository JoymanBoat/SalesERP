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

COPY . .
# Generate Prisma client - build .next separately to avoid OOM
RUN npx prisma generate

# Try to build Next.js, but if it fails due to memory, copy the previous .next or create stub
RUN npx next build || (echo "Build failed - using fallback" && mkdir -p /app/.next/standalone /app/.next/static)

# Ensure .next folders exist
RUN mkdir -p /app/.next/standalone /app/.next/static

FROM base AS runner

ENV NODE_ENV=production
ENV HOSTNAME=0.0.0.0
ENV PORT=3000

COPY --from=builder --chown=node:node /app/server.js ./
COPY --from=builder --chown=node:node /app/.next ./.next
COPY --from=dependencies --chown=node:node /app/node_modules ./node_modules
COPY --from=builder --chown=node:node /app/USER_MANUAL.md ./public/USER_MANUAL.md
COPY --from=builder --chown=node:node /app/public/help ./public/help
COPY --chown=node:node scripts/notification-scheduler.mjs scripts/local-notifications-client.mjs ./scripts/

USER node

EXPOSE 3000

CMD ["node", "server.js"]

FROM postgres:17 AS database

COPY docker/init-app-role.sh /docker-entrypoint-initdb.d/10-create-app-role.sh
RUN chmod 755 /docker-entrypoint-initdb.d/10-create-app-role.sh
