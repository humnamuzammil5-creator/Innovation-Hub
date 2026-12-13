#!/bin/sh
# Starts the AI service and the web server (which also serves the React app) in one container.
set -e
cd /app/ai-service
/opt/venv/bin/uvicorn main:app --host 127.0.0.1 --port 8000 &

# wait up to 60s for the model to finish training
for i in $(seq 1 60); do
  wget -q -O /dev/null http://127.0.0.1:8000/health && break
  sleep 1
done

cd /app/backend
node scripts/init-if-empty.js
exec node server.js
