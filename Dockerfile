FROM node:22-bookworm-slim AS builder

WORKDIR /app
RUN corepack enable

COPY . .
RUN yarn install --immutable || yarn install

# Generar el cliente de Prisma, enums y restaurar package.json de @drpg/prisma
RUN cd ed-be && DATABASE_URL="postgresql://dummy:dummy@localhost:5432/dummy" yarn prisma generate && yarn prisma:postgenerate && cp ../prisma/package.reference.json ../prisma/package.json && cd ..

ARG VITE_API_URL
ARG VITE_API_RELEASE_CHANNEL=production
ENV VITE_API_URL=$VITE_API_URL
ENV VITE_API_RELEASE_CHANNEL=$VITE_API_RELEASE_CHANNEL
ENV NODE_OPTIONS="--max-old-space-size=4096"

RUN yarn run build:core && yarn run build:render && yarn run build:back && yarn run build:front

FROM node:22-bookworm-slim

RUN apt-get update && apt-get install -y --no-install-recommends caddy ca-certificates && rm -rf /var/lib/apt/lists/*
RUN corepack enable

WORKDIR /app
COPY --from=builder /app /app
COPY Caddyfile /etc/caddy/Caddyfile
COPY start-app.sh /app/start-app.sh
RUN chmod +x /app/start-app.sh

CMD ["/app/start-app.sh"]