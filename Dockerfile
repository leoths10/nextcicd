FROM node:26-alpine3.24 AS deps

WORKdIR /app

COPY app/package.json app/package-lock.json ./

RUN npm ci

FROM node:26-alpine3.24 AS builder

WORKDIR /app

COPY --from=deps /app/node_modules ./node_modules

COPY app/ .

ENV NODE_ENV=production

RUN npm run builder

FROM node:26-alpine3.24 AS runner

WORKDIR /app

ENV NODE_ENV=production

ENV PORT=3000

COPY app/package.json app/package-lock.json ./

RUN npm ci --omit=dev

COPY --from=builder /app/.next ./.next

COPY --from=builder /app/public ./public

EXPOSE 3000

CMD ["npm", "start"]