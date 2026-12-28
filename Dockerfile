FROM node:24-bookworm-slim
RUN apt-get update && apt-get install -y --no-install-recommends openssl ca-certificates && rm -rf /var/lib/apt/lists/*
WORKDIR /app
RUN chown node:node /app
USER node
COPY --chown=node:node package*.json ./
COPY --chown=node:node prisma/schema.prisma prisma/
RUN npm ci --no-audit --no-fund && ./node_modules/.bin/prisma generate
COPY --chown=node:node . .
RUN npm run build && mkdir -p /app/data
ENV SPENDLY_DATA=/app/data SPENDLY_CONTAINER=1 NODE_ENV=production
EXPOSE 3000
CMD ["sh","server/start.sh"]
