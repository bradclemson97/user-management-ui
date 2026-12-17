FROM node:24-alpine AS build
WORKDIR /app
COPY package*.json ./
RUN npm ci --silent
COPY . .
RUN npm run build && npm prune --omit=dev

FROM node:24-alpine
# Pick up Alpine security fixes, and drop npm/npx: the runtime image only needs node
RUN apk upgrade --no-cache \
 && rm -rf /usr/local/lib/node_modules/npm /usr/local/bin/npm /usr/local/bin/npx /usr/local/bin/corepack /usr/local/lib/node_modules/corepack
WORKDIR /app
ENV NODE_ENV=production
COPY --from=build /app/package.json ./package.json
COPY --from=build /app/dist ./dist
COPY --from=build /app/node_modules ./node_modules
COPY --from=build /app/views ./views
COPY --from=build /app/public ./public
USER node
EXPOSE 3000
CMD ["node", "dist/server.js"]
