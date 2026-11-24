FROM node:22-slim

WORKDIR /app
COPY --chown=node:node . .
ENV NODE_ENV=production
USER node
EXPOSE 8080
CMD ["node", "server.js"]
