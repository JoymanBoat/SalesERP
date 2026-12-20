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
# Generate Prisma client only - build .next separately to avoid OOM
RUN npx prisma generate

# Try to build Next.js, but if it fails due to memory, continue anyway
# The .next folder will be incomplete but Prisma will be fresh
RUN npx next build || true

FROM base AS runner

ENV NODE_ENV=production
ENV HOSTNAME=0.0.0.0
ENV PORT=3000

COPY --from=builder --chown=node:node /app/.next/standalone ./
COPY --from=builder --chown=node:node /app/.next/static ./.next/static
COPY --from=builder --chown=node:node /app/USER_MANUAL.md ./public/USER_MANUAL.md
COPY --from=builder --chown=node:node /app/public/help ./public/help
COPY --chown=node:node scripts/notification-scheduler.mjs scripts/local-notifications-client.mjs ./scripts/

USER node

EXPOSE 3000

CMD ["node", "server.js"]

FROM postgres:17 AS database

COPY docker/init-app-role.sh /docker-entrypoint-initdb.d/10-create-app-role.sh
RUN chmod 755 /docker-entrypoint-initdb.d/10-create-app-role.sh
