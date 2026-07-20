# TrafficSense AI — Intelligent Driver Assistance System

> **Production-grade traffic sign detection, speed monitoring, fatigue detection, and smart route planning — powered by YOLOv8 and FastAPI.**

---

## Features

| Module | Description |
|---|---|
| 🔍 **Sign Detection** | Real-time traffic sign detection via webcam or image upload (YOLOv8 / OpenCV fallback) |
| 🔊 **Voice Alerts** | Spoken alerts for speed limit signs, stop signs, no-entry, and speed violations |
| 🚗 **Speed Monitor** | Compare vehicle speed against detected sign limit — visual + voice alert |
| 🗺️ **Route & Map** | Leaflet map with GPS, accident-prone zones, and route simulation |
| 😴 **Fatigue Detection** | Eye aspect ratio (EAR) via webcam — drowsiness alerts |
| 🛣️ **Lane Detection** | Canny + Hough line transform for lane departure warning |
| 📋 **Violation Logs** | Persistent log of speed violations (MongoDB or in-memory) |

---

## Quick Start (Windows CMD)

### Prerequisites
- Python 3.10+ → https://www.python.org/downloads/
- Node.js 18+  → https://nodejs.org/
- MongoDB       → https://www.mongodb.com/try/download/community (optional — system runs without it)

### Terminal 1 — Backend

```cmd
cd trafficsense-v2\backend
copy .env.example .env
python -m venv venv
venv\Scripts\activate
pip install -r requirements.txt
python download_model.py
uvicorn app.main:app --host 0.0.0.0 --port 8000 --reload
```

### Terminal 2 — Frontend

```cmd
cd trafficsense-v2\frontend
npm install --legacy-peer-deps
npm start
```

Open **http://localhost:3000** in your browser.

API Documentation: **http://localhost:8000/api/docs**

---

## Docker Compose (All-in-One)

```bash
docker-compose up --build
```

Stops all services:
```bash
docker-compose down
```

---

## Environment Variables

Copy `backend/.env.example` to `backend/.env` and adjust:

```env
MONGODB_URL=mongodb://localhost:27017
DB_NAME=traffic_sign_db
MODEL_PATH=app/ai_module/models/yolov8n.pt
CONFIDENCE_THRESHOLD=0.5
DEBUG=true
```

> **MongoDB is optional.** If unavailable, the system runs in memory-only mode — all features work, but violation logs are lost on restart.

---

## How Sign Detection Works

1. Webcam frame or uploaded image is sent to `/api/detection/frame` or `/api/detection/image`
2. Backend runs YOLOv8 inference (or OpenCV color+shape simulation if model unavailable)
3. Detected signs are returned with label, confidence, and bounding box
4. Frontend reads `speed_limit` from the detected sign
5. If vehicle speed > sign limit → visual badge + voice alert fires immediately
6. Stop / No-Entry signs trigger priority voice alerts

---

## Voice Alerts

| Situation | Alert |
|---|---|
| Speed limit sign detected | *"Speed limit 60 kilometres per hour"* |
| Speed exceeds limit >5 km/h | *"Warning. Slow down. You are 12 over the limit."* |
| Speed exceeds limit >20 km/h | *"Critical! You are 25 kilometres per hour over the speed limit!"* |
| Stop sign | *"Stop sign ahead. Prepare to stop."* |
| No entry | *"No entry sign detected. Do not proceed."* |
| Drowsiness | *"Drowsiness detected. Please take a break."* |

Voice can be toggled on/off from the Detection page controls.

---

## Project Structure

```
trafficsense-v2/
├── backend/
│   ├── app/
│   │   ├── api/routes/          # FastAPI route handlers
│   │   ├── services/            # Business logic (detection, speed, fatigue, lane, map)
│   │   ├── models/schemas.py    # Pydantic data models
│   │   └── core/                # Config + MongoDB connection
│   ├── requirements.txt
│   ├── download_model.py        # Downloads YOLOv8n on first run
│   └── Dockerfile
├── frontend/
│   ├── src/
│   │   ├── components/          # React UI components
│   │   ├── hooks/               # useVoiceAlert, useWebcam, useGeolocation
│   │   └── services/api.js      # Axios API client
│   ├── package.json
│   └── Dockerfile
└── docker-compose.yml
```

---

## API Endpoints

| Method | Endpoint | Description |
|---|---|---|
| POST | `/api/detection/image` | Detect signs in uploaded image |
| POST | `/api/detection/frame` | Detect signs in webcam frame |
| GET  | `/api/detection/model-info` | AI model status |
| GET  | `/api/speed/check` | Compare speed vs limit |
| GET  | `/api/map/accident-zones` | Accident-prone zones near location |
| POST | `/api/fatigue/analyze` | Analyze frame for driver fatigue |
| POST | `/api/lane/detect` | Lane detection on frame |
| GET  | `/api/logs/violations` | Retrieve violation history |
| GET  | `/api/health` | Health check |

Full interactive docs at `/api/docs` (Swagger UI).

---

## Tech Stack

**Backend:** Python 3.11 · FastAPI · YOLOv8 (ultralytics) · OpenCV · Motor (async MongoDB)

**Frontend:** React 18 · React-Leaflet · Recharts · Lucide Icons · Web Speech API

**Infrastructure:** MongoDB · Docker · Nginx · Uvicorn
