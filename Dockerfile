# Small, pinned base image: the Node version only changes when we change it here.
FROM node:20-alpine

# Prisma's query engine needs OpenSSL on Alpine.
RUN apk add --no-cache openssl

WORKDIR /app

# 1. Dependency manifests first, so this layer stays cached until they change.
COPY package*.json ./

# 2. Clean, reproducible install from package-lock.json.
RUN npm ci

# 3. Generate the Prisma client inside the container, for Linux (musl),
#    so it never depends on files generated on the host.
COPY prisma ./prisma
RUN npx prisma generate

# 4. Application source last: editing a .js file does not re-run the slow steps above.
COPY . .

ENV NODE_ENV=production
EXPOSE 3000

# Exec form: Node is PID 1 and receives SIGTERM/SIGINT directly.
CMD ["node", "server.js"]
