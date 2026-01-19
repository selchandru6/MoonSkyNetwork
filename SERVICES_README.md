# Flight Tracker - Service Management Scripts

This directory contains convenient shell scripts to manage the Flight Tracker application services.

## 📋 Available Scripts

### 🚀 Start All Services
```bash
bash start_all.sh
```
**Description:** Starts both Backend and Frontend services together.

**Features:**
- Uses `tmux` to display both services side-by-side (if available)
- Falls back to background mode with log files if tmux is not installed
- Automatically shows startup information and access URLs
- Activates Python virtual environment
- Installs backend dependencies if needed

**Access After Starting:**
- 🎨 Frontend: http://127.0.0.1:5173
- 🌐 Backend API: http://127.0.0.1:8000
- 📚 API Docs: http://127.0.0.1:8000/docs
- ❤️ Health Check: http://127.0.0.1:8000/health

---

### 🛑 Stop All Services
```bash
bash stop_all.sh
```
**Description:** Stops both Backend and Frontend services gracefully.

**Features:**
- Kills tmux session if running
- Stops processes by PID files
- Falls back to killing services by port
- Cleans up PID files

---

### 📊 Check Services Status
```bash
bash status.sh
```
**Description:** Checks if Backend and Frontend services are running and responsive.

**Output:**
- Shows which services are running/stopped
- Tests connectivity to each service
- Displays all access URLs
- Shows tmux session status

---

### Individual Service Scripts

#### Backend Only
```bash
bash start_backend.sh    # Start backend server
bash stop_backend.sh     # Stop backend server
```

#### Frontend Only
```bash
bash start_frontend.sh   # Start frontend dev server
bash stop_frontend.sh    # Stop frontend dev server
```

---

## 🎯 Recommended Workflow

### First Time Setup
```bash
# 1. Organize files from flat structure
bash organize_files.sh

# 2. Set up frontend structure
bash setup_frontend.sh

# 3. Start all services
bash start_all.sh
```

### Daily Development
```bash
# Start all services
bash start_all.sh

# In another terminal, check status
bash status.sh

# When done, stop all services
bash stop_all.sh
```

---

## 🖥️ Terminal Navigation (tmux mode)

When `start_all.sh` uses tmux, you'll see two panes:

**Left Pane:** Backend (FastAPI)
**Right Pane:** Frontend (Vite)

### tmux Keyboard Shortcuts
- `Ctrl+B` then `o` - Switch between panes
- `Ctrl+B` then `x` - Close current pane
- `Ctrl+B` then `z` - Zoom/unzoom pane
- `Ctrl+C` - Stop current service
- Type `exit` - Close tmux session

---

## 📁 Project Structure

```
MoonSkyNetwork/
├── backend/                    # Python FastAPI backend
│   ├── app/
│   │   ├── main.py            # FastAPI app entry point
│   │   ├── config.py          # Configuration
│   │   ├── database/          # Database modules
│   │   ├── services/          # Business logic
│   │   ├── api/               # API routes
│   │   └── utils/             # Utilities (logging, metrics)
│   ├── backend_requirements.txt
│   └── ...
├── frontend/                   # Vue.js + Vite frontend
│   ├── src/
│   │   ├── App.vue            # Root component
│   │   ├── main.js            # Entry point
│   │   ├── pages/             # Page components
│   │   ├── services/          # API services
│   │   ├── router/            # Vue Router
│   │   └── assets/            # Styles & assets
│   ├── package.json
│   ├── vite.config.js
│   └── ...
├── venv/                       # Python virtual environment
├── .logs/                      # Service logs (background mode)
├── .pids/                      # Process IDs (background mode)
├── start_all.sh               # Start both services
├── stop_all.sh                # Stop both services
├── status.sh                  # Check service status
└── README.md                  # This file
```

---

## 🔧 Troubleshooting

### Backend won't start
```bash
# Check if port 8000 is in use
lsof -i :8000

# Check Python environment
source venv/bin/activate
python --version

# Check dependencies
pip list | grep fastapi
```

### Frontend won't start
```bash
# Check if port 5173 is in use
lsof -i :5173

# Check Node.js
node --version
npm --version

# Check dependencies
npm list vue
```

### tmux not working
- Ensure tmux is installed: `brew install tmux`
- Or use background mode (automatic fallback)

### Check logs (background mode)
```bash
tail -f .logs/backend.log
tail -f .logs/frontend.log
```

---

## 📝 Logs & Monitoring

### Background Mode Logs
- **Backend:** `.logs/backend.log`
- **Frontend:** `.logs/frontend.log`

### View Logs
```bash
# Real-time backend logs
tail -f .logs/backend.log

# Real-time frontend logs
tail -f .logs/frontend.log

# View last 50 lines
tail -50 .logs/backend.log
```

---

## 🌐 API Endpoints

### Health Check
```bash
curl http://127.0.0.1:8000/health
```

### Interactive API Documentation
- **Swagger UI:** http://127.0.0.1:8000/docs
- **ReDoc:** http://127.0.0.1:8000/redoc

---

## 💡 Tips

1. **Keep scripts in one terminal:** Use tmux mode with `start_all.sh`
2. **Monitor in separate terminal:** Use `bash status.sh` while running
3. **Fast restarts:** Use `stop_all.sh` followed by `start_all.sh`
4. **Development changes:** Frontend hot-reloads automatically, backend needs restart
5. **Check conflicts:** Use `bash status.sh` if ports seem unavailable

---

## 📧 Support

For issues or questions, check:
- Backend logs: `.logs/backend.log`
- Frontend logs: `.logs/frontend.log`
- API docs: http://127.0.0.1:8000/docs
- Project README: `./README.md`

---

**Last Updated:** January 2026
**Version:** 1.0.0
