#!/bin/bash
# ══════════════════════════════════════════════════════════════
#   TrafficSense AI — Start All Services
# ══════════════════════════════════════════════════════════════

echo ""
echo "╔══════════════════════════════════════════════════════════╗"
echo "║        TrafficSense AI — Starting All Services           ║"
echo "╚══════════════════════════════════════════════════════════╝"
echo ""

# ── Check dependencies ──────────────────────────────────────────
check_cmd() {
    if ! command -v "$1" &> /dev/null; then
        echo "❌ $1 is required but not installed."
        exit 1
    fi
}

check_cmd python3
check_cmd node
check_cmd npm

echo "✅ All system dependencies found"
echo ""

# ── Backend ─────────────────────────────────────────────────────
echo "🐍 Starting Backend (FastAPI) on port 8000..."
cd backend

if [ ! -d "venv" ]; then
    echo "   Creating virtual environment..."
    python3 -m venv venv
fi

source venv/bin/activate
pip install -q --upgrade pip
pip install -q -r requirements.txt
python3 download_model.py 2>/dev/null

uvicorn app.main:app --host 0.0.0.0 --port 8000 --reload &
BACKEND_PID=$!
echo "   Backend PID: $BACKEND_PID"
cd ..

# Wait for backend to start
sleep 3

# ── Frontend ─────────────────────────────────────────────────────
echo ""
echo "⚛️  Starting Frontend (React) on port 3000..."
cd frontend

npm install --legacy-peer-deps --silent
npm start &
FRONTEND_PID=$!
echo "   Frontend PID: $FRONTEND_PID"
cd ..

# ── Info ──────────────────────────────────────────────────────────
echo ""
echo "═══════════════════════════════════════════════════════════"
echo "  🚀 TrafficSense AI is starting up!"
echo ""
echo "  📱 Frontend:  http://localhost:3000"
echo "  🔧 Backend:   http://localhost:8000"
echo "  📚 API Docs:  http://localhost:8000/api/docs"
echo ""
echo "  Press Ctrl+C to stop all services"
echo "═══════════════════════════════════════════════════════════"
echo ""

# ── Cleanup on exit ───────────────────────────────────────────────
trap "echo ''; echo 'Stopping all services...'; kill $BACKEND_PID $FRONTEND_PID 2>/dev/null; exit" INT TERM

wait
