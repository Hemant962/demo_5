# 🧠 MHMS — AI-Powered Multimodal Mental Health Monitoring System

## 🚀 Quick Start

```bash
# Run this setup script first
bash setup.sh

# Start MongoDB
docker run -d -p 27017:27017 --name mhms-mongo mongo:7

# Terminal 1 — Backend
cd backend && npm install && npm run seed && npm run dev

# Terminal 2 — AI Engine
cd ai-engine && pip install -r requirements.txt && python app.py

# Terminal 3 — Frontend
cd frontend && npm install && npm run dev
```

## 🐳 Docker (all services)
```bash
cd docker && docker compose up --build
```

## 🔐 Login
| Role  | Email             | Password   |
|-------|-------------------|------------|
| Admin | admin@mhms.com    | Admin@123  |
| User  | user@mhms.com     | User@123   |

## 📱 Mobile Behavioral Health Scoring
Scores 4 dimensions: Screen-Time Balance · Sleep Quality · Routine Stability · Activity Consistency
Risk flags: excessive screen time, social withdrawal, reduced sleep, high night activity

## 🔗 Key APIs
- `POST /api/auth/login` — JWT login
- `POST /api/behavioral/mobile` — mobile behavioral data
- `POST /api/fusion/compute` — multimodal fusion score
- `GET  /api/admin/dashboard` — admin stats

⚠️ Research tool only — not a medical device.
