@echo off
REM ===== TRAFFIC SENSE v2 - AUTOMATED SETUP SCRIPT =====
REM For Windows
REM Usage: setup.bat

setlocal enabledelayedexpansion

echo.
echo ==========================================
echo Traffic Sense v2 - Setup Wizard
echo ==========================================
echo.

REM ===== STEP 1: Check Prerequisites =====
echo Step 1: Checking Prerequisites...
echo.

REM Check Python
python --version >nul 2>&1
if errorlevel 1 (
    echo Error: Python not found. Please install Python 3.8+
    echo Download from: https://www.python.org/downloads/
    pause
    exit /b 1
)

for /f "tokens=2" %%i in ('python --version 2^>^&1') do set PYTHON_VERSION=%%i
echo ✓ Python %PYTHON_VERSION% found

REM Check Node.js
node --version >nul 2>&1
if errorlevel 1 (
    echo Error: Node.js not found. Please install Node.js 14+
    echo Download from: https://nodejs.org/
    pause
    exit /b 1
)

for /f %%i in ('node --version') do set NODE_VERSION=%%i
echo ✓ Node.js %NODE_VERSION% found

REM Check npm
npm --version >nul 2>&1
if errorlevel 1 (
    echo Error: npm not found. Please install npm
    pause
    exit /b 1
)

for /f %%i in ('npm --version') do set NPM_VERSION=%%i
echo ✓ npm %NPM_VERSION% found

echo.
echo ✓ All prerequisites found!
echo.

REM ===== STEP 2: Setup .env file =====
echo Step 2: Setting up configuration...
echo.

if not exist ".env" (
    echo Creating .env file from template...
    copy .env.example .env >nul
    echo ✓ .env file created
    echo Warning: Edit .env file to add API keys if needed (optional)
) else (
    echo ✓ .env file already exists
)

echo.

REM ===== STEP 3: Setup Backend =====
echo Step 3: Setting up Backend...
echo.

cd backend

if not exist "venv" (
    echo Creating virtual environment...
    python -m venv venv
    echo ✓ Virtual environment created
) else (
    echo ✓ Virtual environment already exists
)

echo Activating virtual environment...
call venv\Scripts\activate.bat

echo Installing Python dependencies...
python -m pip install --upgrade pip
pip install -r requirements.txt
pip install ultralytics opencv-contrib-python numpy scipy matplotlib pillow

echo ✓ Backend dependencies installed

cd ..
echo.

REM ===== STEP 4: Setup Frontend =====
echo Step 4: Setting up Frontend...
echo.

cd frontend

if not exist "node_modules" (
    echo Installing Node dependencies...
    call npm install
    echo ✓ Frontend dependencies installed
) else (
    echo ✓ Node modules already exist
    echo Updating packages...
    call npm update
)

cd ..
echo.

REM ===== STEP 5: Create Necessary Directories =====
echo Step 5: Creating directories...
echo.

if not exist "backend\logs" mkdir backend\logs
if not exist "backend\models" mkdir backend\models
if not exist "data" mkdir data
if not exist "backups" mkdir backups

echo ✓ Directories created
echo.

REM ===== STEP 6: Download Models (Optional) =====
echo Step 6: Downloading AI Models (Optional)...
echo.

set /p DOWNLOAD_MODELS="Download YOLOv8 models for better detection? (y/n): "

if /i "%DOWNLOAD_MODELS%"=="y" (
    echo Downloading models...
    cd backend
    call venv\Scripts\activate.bat
    
    if exist "download_model.py" (
        python download_model.py
        echo ✓ Models downloaded
    ) else (
        echo Warning: download_model.py not found
    )
    
    cd ..
) else (
    echo Skipping model download (will use simulation mode)
)

echo.

REM ===== STEP 7: Create Startup Scripts =====
echo Step 7: Creating startup scripts...
echo.

REM Create backend startup script
(
    @echo off
    cd backend
    call venv\Scripts\activate.bat
    python -m app.main
) > start_backend.bat

REM Create frontend startup script
(
    @echo off
    cd frontend
    call npm start
) > start_frontend.bat

REM Create combined startup script
(
    @echo off
    echo Starting Traffic Sense v2...
    echo.
    
    REM Start backend in new window
    echo Starting backend...
    start "Traffic Sense Backend" cmd /k "call start_backend.bat"
    
    timeout /t 3 /nobreak
    
    REM Start frontend in new window
    echo Starting frontend...
    start "Traffic Sense Frontend" cmd /k "call start_frontend.bat"
    
    echo.
    echo Both services started in new windows
) > start_all.bat

echo ✓ Startup scripts created
echo.

REM ===== STEP 8: Final Summary =====
echo.
echo ==========================================
echo ✓ SETUP COMPLETE!
echo ==========================================
echo.

echo Next Steps:
echo.
echo 1. EDIT CONFIGURATION (Optional)
echo    Open: .env
echo    Add API keys if you have them
echo.

echo 2. START THE APPLICATION
echo.
echo    Option A: Run everything at once
echo    Double-click: start_all.bat
echo.
echo    Option B: Run in separate windows
echo    1. Double-click: start_backend.bat
echo    2. Double-click: start_frontend.bat
echo.

echo 3. OPEN IN BROWSER
echo    Frontend:  http://localhost:3000
echo    Backend:   http://localhost:8000
echo    API Docs:  http://localhost:8000/api/docs
echo.

echo Documentation:
echo    Read: PRODUCTION_README.md
echo.

echo ==========================================
echo Ready to run! Good luck! [Traffic Sense v2]
echo ==========================================
echo.

pause
