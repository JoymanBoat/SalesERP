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

ENV DATABASE_URL=postgresql://build:build@localhost:5432/build?schema=public
ENV NODE_ENV=production
ENV SKIP_ENV_VALIDATION=true
ENV SKIP_TYPE_CHECK=1

COPY . .
# Build with Prisma generation - skip type checking to avoid OOM
RUN NODE_OPTIONS=--max-old-space-size=2048 npx prisma generate && SKIP_ENV_VALIDATION=true SKIP_TYPE_CHECK=1 npx next build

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
