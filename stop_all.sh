#!/bin/bash

################################################################################
# Flight Tracker - Stop All Services Script
#
# This script stops both backend and frontend servers
#
# Usage: bash stop_all.sh
#
################################################################################

# Colors for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo "╔══════════════════════════════════════════════════════════════════╗"
echo "║                                                                  ║"
echo "║  🛑 Flight Tracker - Stopping All Services                      ║"
echo "║                                                                  ║"
echo "╚══════════════════════════════════════════════════════════════════╝"
echo ""

SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"

# Kill tmux session if it exists
if tmux list-sessions 2>/dev/null | grep -q "flight-tracker"; then
    echo -e "${BLUE}Stopping tmux session...${NC}"
    tmux kill-session -t flight-tracker 2>/dev/null
    echo -e "${GREEN}✅ tmux session stopped${NC}"
fi

# Kill processes by PID files if they exist
if [ -f "$SCRIPT_DIR/.pids/backend.pid" ]; then
    BACKEND_PID=$(cat "$SCRIPT_DIR/.pids/backend.pid")
    if ps -p "$BACKEND_PID" > /dev/null 2>&1; then
        kill "$BACKEND_PID"
        echo -e "${GREEN}✅ Backend (PID: $BACKEND_PID) stopped${NC}"
    fi
    rm "$SCRIPT_DIR/.pids/backend.pid"
fi

if [ -f "$SCRIPT_DIR/.pids/frontend.pid" ]; then
    FRONTEND_PID=$(cat "$SCRIPT_DIR/.pids/frontend.pid")
    if ps -p "$FRONTEND_PID" > /dev/null 2>&1; then
        kill "$FRONTEND_PID"
        echo -e "${GREEN}✅ Frontend (PID: $FRONTEND_PID) stopped${NC}"
    fi
    rm "$SCRIPT_DIR/.pids/frontend.pid"
fi

# Kill by port as fallback
echo -e "${BLUE}Stopping services by port...${NC}"

# Stop backend on port 8000
if lsof -Pi :8000 -sTCP:LISTEN -t >/dev/null 2>&1; then
    lsof -ti:8000 | xargs kill -9 2>/dev/null || true
    echo -e "${GREEN}✅ Backend service on port 8000 stopped${NC}"
fi

# Stop frontend on port 5173
if lsof -Pi :5173 -sTCP:LISTEN -t >/dev/null 2>&1; then
    lsof -ti:5173 | xargs kill -9 2>/dev/null || true
    echo -e "${GREEN}✅ Frontend service on port 5173 stopped${NC}"
fi

echo ""
echo -e "${GREEN}═══════════════════════════════════════════════════════════════${NC}"
echo -e "${GREEN}✅ All services stopped!${NC}"
echo -e "${GREEN}═══════════════════════════════════════════════════════════════${NC}"
echo ""

################################################################################
