# ---- 1. build the React frontend ----
FROM node:22-slim AS web
WORKDIR /web
COPY frontend/package*.json ./
RUN npm ci
COPY frontend/ ./
RUN npm run build

# ---- 2. runtime: Node (API + static site) + Python (AI service) ----
FROM node:22-slim
RUN apt-get update && apt-get install -y --no-install-recommends python3 python3-venv wget \
    && rm -rf /var/lib/apt/lists/*
WORKDIR /app

COPY ai-service/requirements.txt ai-service/requirements.txt
RUN python3 -m venv /opt/venv && /opt/venv/bin/pip install --no-cache-dir -r ai-service/requirements.txt

COPY backend/package*.json backend/
RUN cd backend && npm ci --omit=dev

COPY ai-service/ ai-service/
COPY backend/ backend/
COPY --from=web /web/dist frontend/dist
COPY start-all.sh start-all.sh

ENV NODE_ENV=production AI_SERVICE_URL=http://127.0.0.1:8000
EXPOSE 5000
CMD ["sh", "start-all.sh"]
