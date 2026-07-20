#!/bin/bash

# ===== TRAFFIC SENSE v2 - AUTOMATED SETUP SCRIPT =====
# For Linux and macOS
# Usage: ./setup.sh

set -e

echo "=========================================="
echo "🚗 TRAFFIC SENSE v2 - SETUP WIZARD"
echo "=========================================="
echo ""

# Check if running on supported OS
if [[ "$OSTYPE" == "linux-gnu"* ]]; then
    OS="Linux"
    PIP_CMD="pip3"
    PYTHON_CMD="python3"
elif [[ "$OSTYPE" == "darwin"* ]]; then
    OS="macOS"
    PIP_CMD="pip3"
    PYTHON_CMD="python3"
else
    echo "❌ Unsupported OS. Please use Linux or macOS."
    exit 1
fi

echo "✅ Detected OS: $OS"
echo ""

# ===== STEP 1: Check Prerequisites =====
echo "📋 STEP 1: Checking Prerequisites..."
echo ""

# Check Python
if ! command -v $PYTHON_CMD &> /dev/null; then
    echo "❌ Python 3 not found. Please install Python 3.8+"
    echo "   macOS: brew install python3"
    echo "   Ubuntu: sudo apt-get install python3"
    exit 1
fi

PYTHON_VERSION=$($PYTHON_CMD --version 2>&1 | awk '{print $2}')
echo "✅ Python $PYTHON_VERSION found"

# Check Node.js
if ! command -v node &> /dev/null; then
    echo "❌ Node.js not found. Please install Node.js 14+"
    echo "   macOS: brew install node"
    echo "   Ubuntu: sudo apt-get install nodejs npm"
    exit 1
fi

NODE_VERSION=$(node --version)
echo "✅ Node.js $NODE_VERSION found"

# Check npm
if ! command -v npm &> /dev/null; then
    echo "❌ npm not found. Please install npm"
    exit 1
fi

NPM_VERSION=$(npm --version)
echo "✅ npm $NPM_VERSION found"

echo ""
echo "✅ All prerequisites found!"
echo ""

# ===== STEP 2: Setup .env file =====
echo "📋 STEP 2: Setting up configuration..."
echo ""

if [ ! -f ".env" ]; then
    echo "Creating .env file from template..."
    cp .env.example .env
    echo "✅ .env file created"
    echo "⚠️  Edit .env file to add API keys if needed (optional)"
else
    echo "✅ .env file already exists"
fi

echo ""

# ===== STEP 3: Setup Backend =====
echo "📋 STEP 3: Setting up Backend..."
echo ""

if [ ! -d "backend/venv" ]; then
    echo "Creating virtual environment..."
    cd backend
    $PYTHON_CMD -m venv venv
    echo "✅ Virtual environment created"
else
    echo "✅ Virtual environment already exists"
    cd backend
fi

echo "Activating virtual environment..."
source venv/bin/activate

echo "Installing Python dependencies..."
$PIP_CMD install --upgrade pip
$PIP_CMD install -r requirements.txt
$PIP_CMD install ultralytics opencv-contrib-python numpy scipy matplotlib pillow

echo "✅ Backend dependencies installed"

cd ..
echo ""

# ===== STEP 4: Setup Frontend =====
echo "📋 STEP 4: Setting up Frontend..."
echo ""

cd frontend

if [ ! -d "node_modules" ]; then
    echo "Installing Node dependencies..."
    npm install
    echo "✅ Frontend dependencies installed"
else
    echo "✅ Node modules already exist"
    echo "Updating packages..."
    npm update
fi

cd ..
echo ""

# ===== STEP 5: Create Necessary Directories =====
echo "📋 STEP 5: Creating directories..."
echo ""

mkdir -p backend/logs
mkdir -p backend/models
mkdir -p data
mkdir -p backups

echo "✅ Directories created"
echo ""

# ===== STEP 6: Download Models (Optional) =====
echo "📋 STEP 6: Downloading AI Models (Optional)..."
echo ""
read -p "Download YOLOv8 models for better detection? (y/n) " -n 1 -r DOWNLOAD_MODELS
echo ""

if [[ $DOWNLOAD_MODELS =~ ^[Yy]$ ]]; then
    echo "Downloading models..."
    cd backend
    source venv/bin/activate
    
    if [ -f "download_model.py" ]; then
        $PYTHON_CMD download_model.py
        echo "✅ Models downloaded"
    else
        echo "⚠️  download_model.py not found"
    fi
    
    cd ..
else
    echo "⏭️  Skipping model download (will use simulation mode)"
fi

echo ""

# ===== STEP 7: Create Startup Scripts =====
echo "📋 STEP 7: Creating startup scripts..."
echo ""

# Create backend startup script
cat > start_backend.sh << 'EOF'
#!/bin/bash
cd backend
source venv/bin/activate
python -m app.main
EOF

chmod +x start_backend.sh

# Create frontend startup script
cat > start_frontend.sh << 'EOF'
#!/bin/bash
cd frontend
npm start
EOF

chmod +x start_frontend.sh

# Create combined startup script
cat > start_all.sh << 'EOF'
#!/bin/bash

echo "🚗 Starting Traffic Sense v2..."
echo ""

# Start backend in background
echo "Starting backend..."
./start_backend.sh &
BACKEND_PID=$!

sleep 3

# Start frontend
echo "Starting frontend..."
./start_frontend.sh

# If frontend closes, kill backend
kill $BACKEND_PID 2>/dev/null || true
EOF

chmod +x start_all.sh

echo "✅ Startup scripts created"
echo ""

# ===== STEP 8: Final Summary =====
echo "=========================================="
echo "✅ SETUP COMPLETE!"
echo "=========================================="
echo ""

echo "📋 Next Steps:"
echo ""
echo "1️⃣  EDIT CONFIGURATION (Optional)"
echo "   nano .env"
echo "   (Add API keys if you have them)"
echo ""

echo "2️⃣  START THE APPLICATION"
echo ""
echo "   Option A: Run everything at once"
echo "   ./start_all.sh"
echo ""
echo "   Option B: Run in separate terminals"
echo "   Terminal 1: ./start_backend.sh"
echo "   Terminal 2: ./start_frontend.sh"
echo ""

echo "3️⃣  OPEN IN BROWSER"
echo "   Frontend:  http://localhost:3000"
echo "   Backend:   http://localhost:8000"
echo "   API Docs:  http://localhost:8000/api/docs"
echo ""

echo "📚 DOCUMENTATION"
echo "   Read: PRODUCTION_README.md"
echo ""

echo "==========================================="
echo "🎉 Ready to run! Good luck! 🚗✨"
echo "==========================================="
