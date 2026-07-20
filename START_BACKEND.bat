@echo off
echo.
echo ============================================
echo   TrafficSense AI - Backend Startup
echo ============================================
echo.

cd /d "%~dp0backend"

if not exist venv (
    echo Creating virtual environment...
    python -m venv venv
)

call venv\Scripts\activate.bat

echo Installing packages...
pip install -r requirements.txt -q

echo.
echo Checking AI model...
python download_model.py

echo.
echo ============================================
echo   Backend: http://localhost:8000
echo   API Docs: http://localhost:8000/api/docs
echo   Press Ctrl+C to stop
echo ============================================
echo.

python -m uvicorn app.main:app --host 0.0.0.0 --port 8000 --reload
