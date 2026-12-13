@echo off
cd /d "%~dp0"
start "AI service" cmd /k "cd ai-service && .venv\Scripts\python -m uvicorn main:app --port 8000"
start "API" cmd /k "cd backend && npm start"
start "Web" cmd /k "cd frontend && npm run dev"
