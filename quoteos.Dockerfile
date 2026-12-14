FROM node:22-slim
WORKDIR /app
COPY quoteos.mjs ./
ENV NODE_ENV=production PORT=3000 DATA_DIR=/data TRUST_PROXY=1
EXPOSE 3000
CMD ["node", "--disable-warning=ExperimentalWarning", "quoteos.mjs"]
