@echo off
echo.
echo ============================================
echo   TrafficSense AI - Frontend Startup
echo ============================================
echo.

cd /d "%~dp0frontend"

echo Installing / updating packages...
call npm install --legacy-peer-deps

echo.
echo ============================================
echo   Frontend: http://localhost:3000
echo   Press Ctrl+C to stop
echo ============================================
echo.

npm start
