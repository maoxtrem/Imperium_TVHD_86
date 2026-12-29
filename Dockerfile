FROM node:24-bookworm-slim
WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci --omit=dev --no-audit --no-fund
COPY source ./source
COPY pair ./pair
COPY android ./android
COPY production ./production
COPY tools ./tools
RUN apt-get update && apt-get install -y --no-install-recommends python3 && rm -rf /var/lib/apt/lists/* && node android/build93.mjs && python3 tools/restore94.py && npm run build && rm android/vs_vps.apk android/Imperium_TVHD_87.apk android/Imperium_TVHD_88.apk android/Imperium_TVHD_89.apk android/Imperium_TVHD_90.apk
ENV NODE_ENV=production
EXPOSE 8787
CMD ["node","source/prod-server.mjs"]

