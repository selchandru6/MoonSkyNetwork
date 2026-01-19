# 🚀 Flight Tracker - Quick Start Guide

## 📦 New Scripts Created

I've created several convenient shell scripts to manage your Flight Tracker application:

### Main Scripts

| Script | Purpose | Usage |
|--------|---------|-------|
| **start_all.sh** | Start Backend + Frontend together | `bash start_all.sh` |
| **stop_all.sh** | Stop all services | `bash stop_all.sh` |
| **status.sh** | Check if services are running | `bash status.sh` |
| **manage.sh** | Interactive menu (Recommended) | `bash manage.sh` |

### Individual Service Scripts

| Script | Purpose |
|--------|---------|
| `start_backend.sh` | Start backend server only |
| `stop_backend.sh` | Stop backend server only |
| `start_frontend.sh` | Start frontend server only |
| `stop_frontend.sh` | Stop frontend server only |

---

## ⚡ Quick Start

### Option 1: Interactive Manager (Easiest)
```bash
bash manage.sh
```
This opens an interactive menu where you can:
- Start/Stop all services
- Start/Stop individual services  
- View logs
- Check status
- Run setup commands

### Option 2: Start Everything At Once
```bash
bash start_all.sh
```

**Features:**
- ✅ Automatically activates Python virtual environment
- ✅ Shows both backend and frontend in split terminal (tmux)
- ✅ Displays all access URLs
- ✅ Auto-detects and installs missing dependencies

### Option 3: Start Services Separately
```bash
# Terminal 1: Backend
bash start_backend.sh

# Terminal 2: Frontend  
bash start_frontend.sh
```

---

## 🎯 First Time Setup

```bash
# 1. Organize file structure
bash organize_files.sh

# 2. Setup frontend
bash setup_frontend.sh

# 3. Start everything
bash start_all.sh
```

---

## 🌐 Access Your Application

Once services are running:

| Service | URL |
|---------|-----|
| **Frontend App** | http://127.0.0.1:5173 |
| **Backend API** | http://127.0.0.1:8000 |
| **API Documentation** | http://127.0.0.1:8000/docs |
| **Alternative API Docs** | http://127.0.0.1:8000/redoc |
| **Health Check** | http://127.0.0.1:8000/health |

---

## 📊 Check Services Status

```bash
bash status.sh
```

Output shows:
- ✅ Which services are running
- ✅ Port availability
- ✅ Connectivity test results
- ✅ All access URLs

---

## 🛑 Stopping Services

### Stop Everything
```bash
bash stop_all.sh
```

### Stop Individual Services
```bash
bash stop_backend.sh
bash stop_frontend.sh
```

---

## 🖥️ Terminal Layout (start_all.sh)

When using `start_all.sh`, you'll see a split terminal:

```
┌─────────────────────────────────────────────────────────────┐
│                   Backend (Left)                            │
│                   FastAPI + Uvicorn                         │
│                                                             │
│ INFO:     Uvicorn running on http://127.0.0.1:8000 ...     │
│                                                             │
├─────────────────────────────────────────────────────────────┤
│                   Frontend (Right)                          │
│                   Vite Dev Server                           │
│                                                             │
│ ➜  Local:   http://127.0.0.1:5173/                        │
└─────────────────────────────────────────────────────────────┘
```

### Navigation Commands
- `Ctrl+B` then `o` - Switch panes
- `Ctrl+B` then `x` - Close pane
- `Ctrl+C` - Stop service in current pane

---

## 📝 Viewing Logs

### Background Mode (if tmux unavailable)
```bash
# Real-time backend logs
tail -f .logs/backend.log

# Real-time frontend logs
tail -f .logs/frontend.log

# Last 50 lines
tail -50 .logs/backend.log
tail -50 .logs/frontend.log
```

### From Interactive Manager
```bash
bash manage.sh
# Then select option 11 (Backend Logs) or 12 (Frontend Logs)
```

---

## 🔍 Troubleshooting

### Services won't start

**Check port availability:**
```bash
lsof -i :8000    # Check backend port
lsof -i :5173    # Check frontend port
```

**Kill processes on ports:**
```bash
# Backend
lsof -ti:8000 | xargs kill -9

# Frontend
lsof -ti:5173 | xargs kill -9
```

### Virtual environment issues

```bash
# Recreate venv
rm -rf venv
/opt/homebrew/bin/python3.11 -m venv venv
source venv/bin/activate
pip install -r backend/backend_requirements.txt
```

### Frontend dependencies missing

```bash
cd frontend
npm install
```

---

## 📂 Project Structure

```
MoonSkyNetwork/
├── 🐍 backend/              # FastAPI backend (Python)
│   ├── app/
│   │   ├── main.py
│   │   ├── config.py
│   │   ├── database/
│   │   ├── services/
│   │   ├── api/
│   │   └── utils/
│   └── backend_requirements.txt
│
├── 🎨 frontend/             # Vue.js frontend (JavaScript)
│   ├── src/
│   │   ├── App.vue
│   │   ├── main.js
│   │   ├── pages/
│   │   ├── services/
│   │   └── router/
│   ├── package.json
│   └── vite.config.js
│
├── 📜 *.sh                  # Management scripts
│   ├── start_all.sh
│   ├── stop_all.sh
│   ├── status.sh
│   └── manage.sh
│
├── 🐍 venv/                 # Python environment
└── 📁 .logs/                # Service logs (background mode)
```

---

## 💡 Pro Tips

1. **Always use `bash manage.sh`** for easiest management
2. **Keep both services running** in one terminal window with `start_all.sh`
3. **Use `status.sh`** in another terminal to monitor health
4. **Check logs** if services fail to start
5. **Restart with `stop_all.sh` then `start_all.sh`** if issues occur

---

## 📞 Support Commands

```bash
# Check everything is OK
bash status.sh

# View service documentation
less SERVICES_README.md

# Interactive help
bash manage.sh
```

---

## 🎓 Learning Resources

- **Backend API Docs:** http://127.0.0.1:8000/docs
- **Frontend Code:** `frontend/src/`
- **Service Scripts:** `*.sh` files in root directory

---

**Version:** 1.0.0  
**Last Updated:** January 2026  
**Status:** Ready to Use ✈️
