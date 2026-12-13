@echo off
cd /d "%~dp0"
where node >nul 2>nul || (echo Node.js is not installed. See README.md & pause & exit /b 1)
where py >nul 2>nul || (echo Python is not installed. See README.md & pause & exit /b 1)

echo === AI service ===
cd ai-service
if not exist .venv py -m venv .venv
.venv\Scripts\python -m pip install -r requirements.txt || goto :fail
cd ..

echo === Backend ===
cd backend
call npm install || goto :fail
if not exist .env copy .env.example .env >nul
cd ..

echo === Frontend ===
cd frontend
call npm install || goto :fail
if not exist .env copy .env.example .env >nul
cd ..

echo.
echo Setup finished. Now edit backend\.env (PostgreSQL password), run start.bat, then "npm run seed" in backend.
pause
exit /b 0

:fail
echo Setup failed. Read the message above.
pause
exit /b 1
