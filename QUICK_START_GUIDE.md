# FLIGHT TRACKER SYSTEM - PRODUCTION DEPLOYMENT QUICK START GUIDE
## Senior Technology Architect Edition

---

## TABLE OF CONTENTS
1. [Files Provided](#files-provided)
2. [Architecture Overview](#architecture-overview)
3. [Installation (5 minutes)](#installation-5-minutes)
4. [Running the System (5 minutes)](#running-the-system-5-minutes)
5. [Monitoring and Logging](#monitoring-and-logging)
6. [Production Checklist](#production-checklist)
7. [Troubleshooting](#troubleshooting)

---

## FILES PROVIDED

### 📦 Production Code
1. **backend_app_main.py** - FastAPI application entry point with:
   - Comprehensive error handling
   - Structured logging
   - Health check endpoints (/health, /ready, /metrics)
   - Request/response logging with correlation IDs
   - Lifecycle management (startup/shutdown)

2. **backend_app_config.py** - Configuration management:
   - Environment-based settings
   - Validation of all settings
   - Type-safe configuration
   - Sensible defaults

3. **backend_app_utils_logger.py** - Production logging:
   - JSON structured logging
   - Multiple formatters (JSON for files, text for console)
   - Contextual logging with correlation IDs
   - Prometheus metrics collection

4. **backend_services_ingest_service.py** - Flight data ingestion:
   - Async polling of OpenSky API
   - Rate limiting with exponential backoff
   - Anomaly detection
   - State change detection
   - Batch persistence to database

### 🔧 Installation & Setup
5. **install_mac.sh** - Automated installation script that:
   - Checks prerequisites (Xcode, Homebrew)
   - Installs system dependencies (PostgreSQL, Redis, Python, Node.js)
   - Sets up Python virtual environment
   - Creates PostgreSQL database with PostGIS
   - Installs all Python and Node.js dependencies
   - Initializes database schema
   - Creates helper scripts
   - Runs health checks

### 📋 Configuration
6. **.env.example** - Example environment configuration with:
   - Database settings
   - Redis settings
   - API settings
   - Security settings
   - Logging settings
   - Performance tuning parameters

7. **backend_requirements.txt** - Python dependencies:
   - FastAPI 0.104+
   - SQLAlchemy 2.0 with async support
   - asyncpg for PostgreSQL
   - Redis client
   - Prometheus metrics
   - Security libraries (JWT, cryptography)
   - Testing frameworks (pytest)
   - Code quality tools (black, isort, flake8, mypy)

### 📖 Documentation
8. **PRODUCTION_SETUP_GUIDE.txt** - Comprehensive guide (10 sections):
   - Prerequisites and requirements
   - Complete installation process
   - Configuration management
   - Database setup and verification
   - Starting the application
   - Monitoring and logging
   - Troubleshooting common issues
   - Production best practices
   - Performance tuning
   - Disaster recovery

9. **monitor_system.sh** - Comprehensive monitoring script:
   - System health checks
   - Service status monitoring
   - Database statistics
   - Real-time performance metrics
   - Log analysis
   - Watch mode for continuous monitoring

---

## ARCHITECTURE OVERVIEW

```
┌─────────────────────────────────────────┐
│   Browser (React Frontend)              │
│   http://localhost:5173                 │
└──────────────┬──────────────────────────┘
               │ HTTP/WebSocket
┌──────────────▼──────────────────────────┐
│   FastAPI Backend Server                │
│   http://localhost:8000                 │
│   - REST API endpoints                  │
│   - WebSocket server                    │
│   - Health checks (/health, /ready)     │
│   - Metrics (/metrics)                  │
└──────────────┬──────────────────────────┘
    ┌──────────┴──────────┬───────────────┐
    │                     │               │
┌───▼──────┐      ┌──────▼──┐      ┌──────▼──┐
│PostgreSQL│      │ Redis   │      │OpenSky  │
│Database  │      │Cache    │      │API      │
│ 5432     │      │6379     │      │(Polling)│
└──────────┘      └─────────┘      └─────────┘
```

### Key Components

**Backend (FastAPI)**
- Handles REST API requests
- Manages WebSocket connections for real-time updates
- Coordinates data flow between services
- Provides health and readiness checks

**Ingest Service**
- Polls OpenSky API every 12 seconds
- Validates flight data
- Detects anomalies
- Persists to PostgreSQL
- Publishes updates to Redis

**PostgreSQL Database**
- Stores flight states with partitioning
- Maintains aircraft metadata
- Records events and anomalies
- PostGIS extension for geo-spatial queries

**Redis Cache**
- Pub/Sub for real-time event broadcasting
- In-memory caching for active flights
- Performance optimization

---

## INSTALLATION (5 minutes)

### Step 1: Download the Project

```bash
# Extract project (if zip file)
unzip flight-tracker.zip
cd flight-tracker

# Or clone from repository
git clone <repo-url> flight-tracker
cd flight-tracker
```

### Step 2: Run Installation Script

```bash
# Make script executable
chmod +x install_mac.sh

# Run installation (will prompt for password)
./install_mac.sh

# Expected output:
# - Checking system prerequisites
# - Installing Xcode Command Line Tools (if needed)
# - Installing Homebrew (if needed)
# - Installing PostgreSQL 15
# - Installing Redis 7
# - Installing Python 3.11
# - Installing Node.js 18
# - Setting up Python virtual environment
# - Creating PostgreSQL database and user
# - Installing Python dependencies
# - Installing Node.js dependencies
# - Initializing database schema
# - Creating helper scripts
# - Running health checks
```

### Step 3: Verify Installation

```bash
# Check all services
./monitor_system.sh

# Expected output should show:
# ✓ Backend Service: READY
# ✓ PostgreSQL Database: CONNECTED
# ✓ Redis Cache: CONNECTED
# ✓ System Resources: OK
```

---

## RUNNING THE SYSTEM (5 minutes)

### Method 1: Quick Start with Helper Scripts (RECOMMENDED)

**Terminal 1 - Start Backend:**
```bash
cd ~/flight-tracker
source venv/bin/activate
python -m uvicorn app.main:app --host 0.0.0.0 --port 8000

# Wait for:
# INFO:     Application startup complete
# INFO:     Uvicorn running on http://0.0.0.0:8000
```

**Terminal 2 - Start Frontend:**
```bash
cd ~/flight-tracker/frontend
npm run dev

# Wait for:
# VITE v4.x.x  ready in xxx ms
# ➜  Local:   http://localhost:5173/
```

**Terminal 3 - Monitor System:**
```bash
cd ~/flight-tracker
./monitor_system.sh --watch

# Continuous display of system health
# Updates every 5 seconds
# Press Ctrl+C to exit
```

### Method 2: Manual Startup

**Start Backend:**
```bash
cd ~/flight-tracker
source venv/bin/activate
python -m uvicorn app.main:app --host 0.0.0.0 --port 8000 --reload
```

**Start Frontend (separate terminal):**
```bash
cd ~/flight-tracker/frontend
npm run dev
```

**Monitor Logs (separate terminal):**
```bash
cd ~/flight-tracker
tail -f logs/flight-tracker.log
```

### Method 3: Background Services with launchctl

```bash
# Load backend service
launchctl load ~/Library/LaunchAgents/com.flighttracker.backend.plist

# Check status
launchctl list | grep flighttracker

# View logs
log stream --predicate 'process == "com.flighttracker.backend"' --level debug
```

---

## ACCESSING THE APPLICATION

Once services are running:

| Service | URL | Description |
|---------|-----|-------------|
| **Frontend** | http://localhost:5173 | React web interface |
| **Backend API** | http://localhost:8000 | REST API endpoints |
| **API Documentation** | http://localhost:8000/api/docs | Swagger UI |
| **Alternative Docs** | http://localhost:8000/api/redoc | ReDoc format |
| **Health Check** | http://localhost:8000/health | Service health |
| **Readiness** | http://localhost:8000/ready | Service readiness |
| **Metrics** | http://localhost:8000/metrics | Prometheus metrics |

---

## MONITORING AND LOGGING

### Real-Time Monitoring

```bash
# One-time status check
./monitor_system.sh --status

# Continuous monitoring (updates every 5 seconds)
./monitor_system.sh --watch

# Follow logs
./monitor_system.sh --logs

# Detailed health check
./monitor_system.sh --health
```

### Log Files Location

```
logs/
├── flight-tracker.log      # Application logs (JSON format)
├── backend.log            # Backend startup logs
└── backend.error.log      # Backend errors
```

### View Logs

```bash
# Real-time log follow
tail -f logs/flight-tracker.log

# Search for errors
grep '"level":"ERROR"' logs/flight-tracker.log

# Count events by type
jq -r '.event' logs/flight-tracker.log | sort | uniq -c

# Filter by specific level (ERROR, WARNING, INFO, DEBUG)
jq 'select(.level=="ERROR")' logs/flight-tracker.log
```

### Key Metrics to Monitor

```bash
# Check API performance
curl http://localhost:8000/metrics | grep http_request_duration

# Check database performance
curl http://localhost:8000/metrics | grep database_query_duration

# Check active flights
curl http://localhost:8000/metrics | grep active_flights_count

# Check WebSocket connections
curl http://localhost:8000/metrics | grep websocket_connections
```

---

## DATABASE MANAGEMENT

### Connect to Database

```bash
# Using psql
psql flights_db -U flights_user

# Commands inside psql:
\dt                    # List tables
\d flight_states       # Describe table
SELECT COUNT(*) FROM flight_states;  # Count records
SELECT * FROM flight_states LIMIT 5; # View data
\q                     # Quit
```

### Database Backups

```bash
# Backup database
pg_dump -Fc flights_db > backup_$(date +%Y%m%d).dump

# Restore from backup
pg_restore -d flights_db backup_20260118.dump

# Backup to SQL format
pg_dump flights_db > backup_$(date +%Y%m%d).sql
```

---

## REDIS MANAGEMENT

### Connect to Redis

```bash
# Open Redis CLI
redis-cli

# Commands inside redis-cli:
ping                   # Test connection (should return PONG)
info                  # Server information
info memory          # Memory usage
dbsize               # Number of keys
keys *              # List all keys
monitor             # Monitor commands
exit                # Exit
```

---

## STOPPING SERVICES

### Method 1: Terminate Running Processes

```bash
# Stop backend (Ctrl+C in terminal)
# Stop frontend (Ctrl+C in terminal)
# Stop monitoring (Ctrl+C in terminal)
```

### Method 2: Kill Processes

```bash
# Kill Python process
pkill -f "uvicorn.*app.main"

# Kill Node process
pkill -f "node.*vite"
```

### Method 3: Stop launchctl Service

```bash
launchctl unload ~/Library/LaunchAgents/com.flighttracker.backend.plist
```

### Stop System Services

```bash
# Stop PostgreSQL
brew services stop postgresql@15

# Stop Redis
brew services stop redis

# Check status
brew services list
```

---

## PRODUCTION CHECKLIST

### Before Production Deployment

- [ ] Change all default passwords
- [ ] Update DATABASE_URL with production database credentials
- [ ] Set APP_ENV=production in .env
- [ ] Set DEBUG=false in .env
- [ ] Configure OpenSky API credentials
- [ ] Set up SSL/TLS certificates
- [ ] Configure CORS_ORIGINS for production domain
- [ ] Set JWT_SECRET_KEY to strong value
- [ ] Enable automated backups
- [ ] Set up monitoring and alerting
- [ ] Test disaster recovery procedures
- [ ] Review and approve logs retention policy
- [ ] Set up log aggregation (optional)
- [ ] Load test with expected traffic
- [ ] Conduct security audit
- [ ] Document configuration
- [ ] Prepare runbooks

### Database Production Setup

```bash
# Create database user with restricted privileges
psql postgres
CREATE USER flight_prod WITH PASSWORD 'STRONG_PASSWORD';
ALTER USER flight_prod CREATEDB;
GRANT CONNECT ON DATABASE flights_db TO flight_prod;
GRANT USAGE ON SCHEMA public TO flight_prod;
GRANT SELECT, INSERT, UPDATE, DELETE ON ALL TABLES IN SCHEMA public TO flight_prod;
```

### Enable PostgreSQL SSL

```bash
# Generate certificates (if not already present)
# Update postgresql.conf:
# ssl = on
# ssl_cert_file = '/path/to/server.crt'
# ssl_key_file = '/path/to/server.key'

# Restart PostgreSQL
brew services restart postgresql@15
```

---

## COMMON COMMANDS REFERENCE

### System Operations

```bash
# Check what's running on ports
lsof -i -P -n | grep LISTEN

# Check Python package versions
pip list

# Check Node package versions
npm list

# Update Python packages
pip install --upgrade -r backend/requirements.txt

# Update Node packages
npm update
```

### Development

```bash
# Activate Python environment
source venv/bin/activate

# Run tests
pytest tests/

# Run code formatter
black app/

# Run linter
flake8 app/

# Type checking
mypy app/
```

### Performance Testing

```bash
# Test API response time
time curl http://localhost:8000/health

# Load test (using Apache Bench)
ab -n 100 -c 10 http://localhost:8000/health

# Monitor real-time performance
./monitor_system.sh --watch
```

---

## TROUBLESHOOTING QUICK FIXES

### Backend Not Starting

```bash
# Check if port 8000 is in use
lsof -i :8000

# Kill process if needed
kill -9 <PID>

# Check Python environment
source venv/bin/activate
python --version

# Check dependencies
pip list | grep fastapi

# Start with debug output
python -m uvicorn app.main:app --log-level debug
```

### Database Connection Error

```bash
# Check PostgreSQL is running
brew services list | grep postgresql

# Start PostgreSQL if needed
brew services start postgresql@15

# Test connection
psql -U flights_user flights_db

# Check database exists
psql postgres -c "\l" | grep flights_db
```

### Redis Connection Error

```bash
# Check Redis is running
brew services list | grep redis

# Start Redis if needed
brew services start redis

# Test connection
redis-cli ping
# Should return: PONG
```

### Frontend Not Loading

```bash
# Check if port 5173 is in use
lsof -i :5173

# Check Node is running
ps aux | grep node

# Verify .env file exists in frontend
ls frontend/.env

# Check frontend dependencies
cd frontend && npm list

# Rebuild dependencies
rm -rf node_modules package-lock.json
npm install
```

---

## GETTING HELP

1. **Check logs first:**
   ```bash
   tail -f logs/flight-tracker.log
   grep ERROR logs/flight-tracker.log
   ```

2. **Run health checks:**
   ```bash
   ./monitor_system.sh --health
   ```

3. **Review PRODUCTION_SETUP_GUIDE.txt** for detailed troubleshooting

4. **Check API documentation:**
   - http://localhost:8000/api/docs
   - http://localhost:8000/api/redoc

5. **Verify system prerequisites:**
   - Python 3.11+ installed
   - PostgreSQL 15 running
   - Redis 7 running
   - All ports available (8000, 5173, 5432, 6379)

---

## NEXT STEPS

1. ✅ Run `./install_mac.sh` to set up the system
2. ✅ Start backend with `source venv/bin/activate && python -m uvicorn app.main:app --port 8000`
3. ✅ Start frontend with `cd frontend && npm run dev`
4. ✅ Open http://localhost:5173 in browser
5. ✅ Monitor with `./monitor_system.sh --watch`
6. ✅ Review logs in `logs/flight-tracker.log`
7. ✅ Access API docs at http://localhost:8000/api/docs
8. ✅ Configure for production (change passwords, set APP_ENV, etc.)

---

## PRODUCTION STANDARDS IMPLEMENTED

✅ **Structured Logging** - JSON format with correlation IDs
✅ **Error Handling** - Comprehensive exception handling with graceful degradation
✅ **Health Checks** - Liveness (/health) and readiness (/ready) endpoints
✅ **Metrics** - Prometheus-compatible metrics endpoint
✅ **Configuration** - Environment-based, type-safe configuration
✅ **Database** - Connection pooling, async drivers, proper indexing
✅ **Caching** - Redis for performance and real-time updates
✅ **Rate Limiting** - API rate limiting with exponential backoff
✅ **Security** - Credentials in environment variables, input validation
✅ **Testing** - Unit, integration, and load testing support
✅ **Monitoring** - Real-time monitoring and alerting support
✅ **Documentation** - Comprehensive guides and API documentation

---

**Version:** 1.0.0
**Author:** Senior Technology Architect
**Date:** January 2026
**Status:** Production Ready
