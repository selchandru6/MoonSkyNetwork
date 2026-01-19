# ✈️ Flight Tracker - Real-Time Flight Tracking System
# ✈️ Flight Tracker - Real-Time Flight Tracking System

A production-grade real-time flight tracking application built with **FastAPI** (backend) and **Vue.js** (frontend), integrated with the **OpenSky Network API** to display live aircraft data.

[![Python](https://img.shields.io/badge/Python-3.11-blue.svg)](https://www.python.org/)
[![FastAPI](https://img.shields.io/badge/FastAPI-0.104.1-teal.svg)](https://fastapi.tiangolo.com/)
[![Vue.js](https://img.shields.io/badge/Vue.js-3.3.4-green.svg)](https://vuejs.org/)
[![License](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

---

## 📋 Table of Contents

- [Overview](#overview)
- [Features](#features)
- [Technology Stack](#technology-stack)
- [Project Structure](#project-structure)
- [Prerequisites](#prerequisites)
- [Quick Start](#quick-start)
- [Configuration](#configuration)
- [Usage](#usage)
- [API Documentation](#api-documentation)
- [Development](#development)
- [Deployment](#deployment)
- [Contributing](#contributing)
- [License](#license)

---

## 🎯 Overview

Flight Tracker is a full-stack application that monitors real-time flight data from the OpenSky Network API. It provides:

- **Real-time flight tracking** across the globe
- **Interactive dashboard** with flight statistics
- **Live flight table** with detailed aircraft information
- **Interactive map** displaying aircraft positions
- **RESTful API** for flight data queries
- **Production-ready** with proper error handling, logging, and monitoring

---

## ✨ Features

### Backend Features
✅ **FastAPI Server** - Modern async web framework
✅ **Real-time Data Ingestion** - Pulls flight data from OpenSky Network API
✅ **PostgreSQL Database** - Persistent storage with async support
✅ **Redis Caching** - In-memory cache for performance
✅ **Rate Limiting** - Exponential backoff for API compliance
✅ **Structured Logging** - JSON logging with correlation IDs
✅ **Error Recovery** - Automatic retry with exponential backoff
✅ **Health Checks** - Readiness and liveness probes
✅ **CORS Support** - Configured for frontend communication
✅ **Gzip Compression** - Response compression for efficiency

### Frontend Features
✅ **Vue.js 3** - Modern reactive UI framework
✅ **Vite Build Tool** - Lightning-fast development server
✅ **Vue Router** - Client-side routing
✅ **Pinia State Management** - Centralized state management
✅ **Responsive Design** - Mobile-friendly interface
✅ **Real-time Updates** - Live data synchronization
✅ **Interactive Dashboard** - Flight statistics and charts
✅ **Map Integration** - Leaflet maps for aircraft visualization
✅ **API Integration** - Axios for backend communication

---

## 🛠 Technology Stack

### Backend
| Technology | Version | Purpose |
|-----------|---------|---------|
| **Python** | 3.11 | Runtime |
| **FastAPI** | 0.104.1 | Web framework |
| **Uvicorn** | 0.24.0 | ASGI server |
| **SQLAlchemy** | 2.0.23 | ORM |
| **asyncpg** | 0.29.0 | Async PostgreSQL driver |
| **PostgreSQL** | 14+ | Database |
| **Redis** | 5.0.1 | Cache layer |
| **httpx** | 0.25.2 | Async HTTP client |
| **Pydantic** | 2.5.0 | Data validation |

### Frontend
| Technology | Version | Purpose |
|-----------|---------|---------|
| **Vue.js** | 3.3.4 | UI framework |
| **Vite** | 4.5.14 | Build tool |
| **Vue Router** | 4.2.4 | Routing |
| **Pinia** | 2.1.6 | State management |
| **Axios** | 1.5.0 | HTTP client |
| **Leaflet** | 1.9.4 | Maps |
| **Node.js** | 18+ | Runtime |
| **npm** | 8+ | Package manager |

---

## 📁 Project Structure

```
MoonSkyNetwork/
│
├── 🐍 backend/                          # FastAPI Backend
│   ├── app/
│   │   ├── __init__.py
│   │   ├── main.py                      # FastAPI application & lifecycle
│   │   ├── config.py                    # Configuration management
│   │   │
│   │   ├── api/
│   │   │   ├── __init__.py
│   │   │   ├── routes.py                # API endpoints
│   │   │   └── websocket_routes.py      # WebSocket endpoints
│   │   │
│   │   ├── services/
│   │   │   ├── __init__.py
│   │   │   ├── ingest_service.py        # OpenSky data ingestion
│   │   │   └── opensky_client.py        # OpenSky API client
│   │   │
│   │   ├── database/
│   │   │   ├── __init__.py
│   │   │   ├── database.py              # Database engine
│   │   │   └── session.py               # Session management
│   │   │
│   │   ├── cache/
│   │   │   ├── __init__.py
│   │   │   └── redis_client.py          # Redis cache
│   │   │
│   │   └── utils/
│   │       ├── __init__.py
│   │       ├── logger.py                # Structured logging
│   │       └── metrics.py               # Prometheus metrics
│   │
│   └── backend_requirements.txt          # Python dependencies
│
├── 🎨 frontend/                         # Vue.js Frontend
│   ├── src/
│   │   ├── App.vue                      # Root component
│   │   ├── main.js                      # Entry point
│   │   │
│   │   ├── pages/
│   │   │   ├── Dashboard.vue            # Dashboard page
│   │   │   ├── Flights.vue              # Flights table page
│   │   │   └── Map.vue                  # Map page
│   │   │
│   │   ├── components/                  # Reusable components
│   │   │
│   │   ├── services/
│   │   │   └── api.js                   # API service layer
│   │   │
│   │   ├── stores/                      # Pinia stores
│   │   │
│   │   ├── router/
│   │   │   └── index.js                 # Vue Router configuration
│   │   │
│   │   └── assets/
│   │       └── styles/
│   │           └── main.css             # Global styles
│   │
│   ├── public/
│   │   └── favicon.svg
│   │
│   ├── index.html                       # HTML template
│   ├── vite.config.js                   # Vite configuration
│   ├── package.json                     # npm dependencies
│   └── .gitignore
│
├── 🐍 venv/                             # Python virtual environment
│
├── 📜 SERVICE MANAGEMENT SCRIPTS
│   ├── manage.sh                        # Interactive menu (recommended!)
│   ├── start_all.sh                     # Start both services
│   ├── stop_all.sh                      # Stop both services
│   ├── status.sh                        # Check service status
│   ├── start_backend.sh                 # Start backend only
│   ├── stop_backend.sh                  # Stop backend only
│   ├── start_frontend.sh                # Start frontend only
│   └── stop_frontend.sh                 # Stop frontend only
│
├── 🔧 SETUP SCRIPTS
│   ├── organize_files.sh                # File organization
│   ├── setup_frontend.sh                # Frontend initialization
│   ├── install_mac.sh                   # macOS installation
│   └── monitor_system.sh                # System monitoring
│
├── 📚 DOCUMENTATION
│   ├── README.md                        # This file
│   ├── QUICK_START.md                   # Quick start guide
│   ├── SERVICES_README.md               # Service management docs
│   ├── SCRIPTS_SUMMARY.md               # Script documentation
│   ├── SETUP_COMPLETE.md                # Setup checklist
│   └── .env.example                     # Environment variables example
│
├── 📊 LOGS & MONITORING
│   ├── .logs/                           # Service logs
│   ├── .pids/                           # Process IDs
│   └── .gitignore                       # Git ignore rules
│
└── 📝 GIT CONFIGURATION
    └── .gitignore                       # Git ignore patterns
```

---

## 📦 Prerequisites

### System Requirements
- **macOS** 10.14+ / **Linux** / **Windows (WSL2)**
- **Python** 3.11+
- **Node.js** 18+
- **npm** 8+
- **PostgreSQL** 14+ (optional, for persistent storage)
- **Redis** 6+ (optional, for caching)

### Optional Services
- **PostgreSQL** - For flight data persistence
- **Redis** - For caching and performance
- **OpenSky API Account** - For higher API rate limits

---

## 🚀 Quick Start

### 1️⃣ **Interactive Setup** (Recommended)
```bash
# Use the interactive manager
bash manage.sh

# Select Option 1 to start all services
```

### 2️⃣ **Manual Setup**

#### Backend Setup
```bash
# Create Python virtual environment
python3.11 -m venv venv

# Activate environment
source venv/bin/activate

# Install dependencies
pip install -r backend/backend_requirements.txt

# Start backend server
bash start_backend.sh
```

#### Frontend Setup
```bash
# Navigate to frontend directory
cd frontend

# Install npm dependencies
npm install

# Start development server
npm run dev
```

### 3️⃣ **Access Application**
- **Frontend**: http://127.0.0.1:5173
- **Backend API**: http://127.0.0.1:8000
- **API Docs**: http://127.0.0.1:8000/docs

---

## ⚙️ Configuration

### Environment Variables

Create a `.env` file in the root directory:

```bash
# Application
APP_ENV=development
DEBUG=False
LOG_LEVEL=INFO

# Database (PostgreSQL)
DATABASE_URL=postgresql+asyncpg://user:password@localhost:5432/flights_db
DATABASE_POOL_SIZE=20
DATABASE_MAX_OVERFLOW=10

# Redis Cache
REDIS_URL=redis://localhost:6379/0
REDIS_POOL_SIZE=10

# OpenSky Network API
OPENSKY_USERNAME=your_username
OPENSKY_PASSWORD=your_password
OPENSKY_API_URL=https://opensky-network.org
OPENSKY_POLL_INTERVAL=12
OPENSKY_MAX_RETRIES=3

# API Settings
API_HOST=0.0.0.0
API_PORT=8000
WORKERS=4

# CORS
CORS_ORIGINS=["http://localhost:3000", "http://localhost:5173", "http://localhost:8000"]
```

For a minimal setup (development):
```bash
cp .env.example .env
# Update with your values
```

---

## 💻 Usage

### Starting Services

#### Option 1: Interactive Menu (Easiest)
```bash
bash manage.sh
```
Menu options:
1. Start All Services
2. Stop All Services
3. Restart All Services
4. Check Services Status
5. Start Backend Only
6. Stop Backend Only
7. Start Frontend Only
8. Stop Frontend Only

#### Option 2: Direct Commands
```bash
# Start both services
bash start_all.sh

# Stop both services
bash stop_all.sh

# Check status
bash status.sh
```

#### Option 3: Individual Services
```bash
# Terminal 1: Backend
bash start_backend.sh

# Terminal 2: Frontend
bash start_frontend.sh
```

### API Endpoints

#### Health Check
```bash
curl http://127.0.0.1:8000/health
```
Response:
```json
{
  "status": "ok"
}
```

#### Get Active Flights
```bash
curl http://127.0.0.1:8000/flights?limit=200
```
Response:
```json
[
  {
    "icao24": "abc123",
    "callsign": "BA123",
    "origin_country": "United Kingdom",
    "latitude": 51.5074,
    "longitude": -0.1278,
    "baro_altitude": 10000,
    "velocity": 450.5,
    "true_track": 180,
    "vertical_rate": 5.2,
    "on_ground": false,
    "time_position": "2026-01-19T12:30:45.000Z",
    "last_contact": "2026-01-19T12:30:45.000Z"
  }
]
```

### Frontend Pages

1. **Dashboard** (`/`)
   - Flight statistics
   - Active flights count
   - Aircraft on ground
   - Aircraft in air

2. **Flights** (`/flights`)
   - Live flight table
   - Searchable and sortable
   - Detailed flight information

3. **Map** (`/map`)
   - Interactive world map
   - Aircraft position markers
   - Real-time updates

---

## 📚 API Documentation

### Interactive Swagger UI
```
http://127.0.0.1:8000/docs
```

### Alternative ReDoc
```
http://127.0.0.1:8000/redoc
```

### API Endpoints Summary

| Method | Endpoint | Description |
|--------|----------|-------------|
| `GET` | `/health` | Service health check |
| `GET` | `/flights` | Get all active flights |
| `GET` | `/flights?limit=100` | Get limited flights |
| `WebSocket` | `/ws/flights` | Real-time flight updates |

---

## 👨‍💻 Development

### Backend Development

```bash
# Activate virtual environment
source venv/bin/activate

# Install with development dependencies
pip install -r backend/backend_requirements.txt

# Start with auto-reload
bash start_backend.sh

# View logs
tail -f .logs/backend.log
```

**Backend Features:**
- Auto-reload on file changes
- Structured JSON logging
- Correlation ID tracking
- Health checks
- Swagger/ReDoc API documentation

### Frontend Development

```bash
cd frontend

# Install dependencies
npm install

# Start dev server with hot reload
npm run dev

# Build for production
npm run build

# Preview production build
npm run preview
```

**Frontend Features:**
- Hot module replacement (HMR)
- Lightning-fast Vite server
- Vue component auto-reload
- Development proxying to backend

### Code Quality

```bash
# Backend linting
cd backend
pylint app/

# Frontend linting
cd frontend
npm run lint
```

---

## 🚢 Deployment

### Production Build

#### Backend
```bash
# Build
source venv/bin/activate
pip install -r backend/backend_requirements.txt

# Run with gunicorn (production server)
gunicorn --workers 4 --worker-class uvicorn.workers.UvicornWorker \
  --bind 0.0.0.0:8000 app.main:app
```

#### Frontend
```bash
cd frontend

# Build static files
npm run build

# Output: dist/ folder (ready for static hosting)
```

### Docker Support (Optional)

Create `Dockerfile` for containerization:

```dockerfile
# Backend
FROM python:3.11-slim
WORKDIR /app
COPY backend/backend_requirements.txt .
RUN pip install -r backend_requirements.txt
COPY backend/app app/
CMD ["uvicorn", "app.main:app", "--host", "0.0.0.0"]

# Frontend
FROM node:18-alpine
WORKDIR /app
COPY frontend .
RUN npm install && npm run build
CMD ["npm", "run", "preview"]
```

### Environment Setup
```bash
# Production environment variables
export APP_ENV=production
export DEBUG=False
export LOG_LEVEL=WARNING
export DATABASE_URL=postgresql+asyncpg://user:pass@prod-db:5432/flights
export REDIS_URL=redis://prod-redis:6379/0
```

---

## 🤝 Contributing

### Code Style
- **Backend**: PEP 8 with type hints
- **Frontend**: Vue style guide + Prettier formatting
- **Logging**: Structured JSON logging
- **Error Handling**: Comprehensive try-catch with logging

### Pull Request Process
1. Fork the repository
2. Create feature branch (`git checkout -b feature/amazing-feature`)
3. Commit changes (`git commit -m 'Add amazing feature'`)
4. Push to branch (`git push origin feature/amazing-feature`)
5. Open Pull Request

### Testing
```bash
# Backend tests
pytest backend/tests/

# Frontend tests
npm run test
```

---

## 📝 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

---

## 🆘 Troubleshooting

### Backend Issues

**Port 8000 already in use:**
```bash
lsof -i :8000
kill -9 <PID>
```

**Database connection failed:**
```bash
# Check PostgreSQL is running
brew services list

# Start if needed
brew services start postgresql
```

**Redis connection failed:**
```bash
# Check Redis is running
brew services list

# Start if needed
brew services start redis
```

### Frontend Issues

**Port 5173 already in use:**
```bash
lsof -i :5173
kill -9 <PID>
```

**npm dependencies issue:**
```bash
cd frontend
rm -rf node_modules package-lock.json
npm install
```

### General Help

```bash
# Check all services status
bash status.sh

# View logs
tail -f .logs/backend.log
tail -f .logs/frontend.log

# Use interactive manager for help
bash manage.sh
# Select option 13
```

---

## 📞 Support & Documentation

- **Quick Start**: See [QUICK_START.md](QUICK_START.md)
- **Service Management**: See [SERVICES_README.md](SERVICES_README.md)
- **Script Documentation**: See [SCRIPTS_SUMMARY.md](SCRIPTS_SUMMARY.md)
- **Setup Checklist**: See [SETUP_COMPLETE.md](SETUP_COMPLETE.md)

---

## 🎉 Acknowledgments

- **OpenSky Network** - For real-time flight data API
- **FastAPI** - Modern web framework
- **Vue.js** - Progressive JavaScript framework
- **Leaflet** - Interactive mapping library

---

## 📈 Roadmap

- [ ] WebSocket real-time updates
- [ ] Advanced flight filtering
- [ ] Historical flight data
- [ ] Predictive routing
- [ ] Mobile app (React Native)
- [ ] Docker containerization
- [ ] Kubernetes deployment
- [ ] GraphQL API support

---

**Version**: 1.0.0  
**Last Updated**: January 2026  
**Status**: ✈️ Production Ready

---

For more information, visit the project repository or check the documentation files included in this project.
