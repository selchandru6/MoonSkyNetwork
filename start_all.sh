#!/bin/bash

################################################################################
# Flight Tracker - Start All Services Script
#
# This script starts both backend and frontend servers in separate terminals
# allowing you to see the output from both simultaneously
#
# Usage: bash start_all.sh
#
################################################################################

set -e

# Colors for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

# Get the directory where the script is located
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"

echo "╔══════════════════════════════════════════════════════════════════╗"
echo "║                                                                  ║"
echo "║  🚀 Flight Tracker - Starting All Services                      ║"
echo "║                                                                  ║"
echo "╚══════════════════════════════════════════════════════════════════╝"
echo ""

# Check if required directories exist
if [ ! -d "$SCRIPT_DIR/backend" ]; then
    echo -e "${RED}❌ ERROR: backend folder not found!${NC}"
    exit 1
fi

if [ ! -d "$SCRIPT_DIR/frontend" ]; then
    echo -e "${RED}❌ ERROR: frontend folder not found!${NC}"
    exit 1
fi

# Check if virtual environment exists
if [ ! -d "$SCRIPT_DIR/venv" ]; then
    echo -e "${YELLOW}⚠️  Virtual environment not found!${NC}"
    echo "Creating virtual environment..."
    /opt/homebrew/bin/python3.11 -m venv "$SCRIPT_DIR/venv"
    source "$SCRIPT_DIR/venv/bin/activate"
    pip install --upgrade pip setuptools wheel > /dev/null 2>&1
    pip install -r "$SCRIPT_DIR/backend/backend_requirements.txt" > /dev/null 2>&1
fi

echo -e "${BLUE}═══════════════════════════════════════════════════════════════${NC}"
echo -e "${BLUE}Starting Services...${NC}"
echo -e "${BLUE}═══════════════════════════════════════════════════════════════${NC}"
echo ""

# Create logs directory
mkdir -p "$SCRIPT_DIR/.logs"

# Function to start backend
start_backend() {
    cd "$SCRIPT_DIR/backend"
    source "$SCRIPT_DIR/venv/bin/activate"
    
    echo -e "${CYAN}[BACKEND]${NC} Starting FastAPI server..."
    python -m uvicorn app.main:app --host 127.0.0.1 --port 8000 --reload
}

# Function to start frontend
start_frontend() {
    cd "$SCRIPT_DIR/frontend"
    
    echo -e "${CYAN}[FRONTEND]${NC} Starting Vite dev server..."
    npm run dev
}

# Function to show startup info
show_info() {
    sleep 2
    echo ""
    echo -e "${GREEN}═══════════════════════════════════════════════════════════════${NC}"
    echo -e "${GREEN}✅ All Services Started Successfully!${NC}"
    echo -e "${GREEN}═══════════════════════════════════════════════════════════════${NC}"
    echo ""
    echo -e "${CYAN}Backend Services:${NC}"
    echo -e "  🌐 API Server:     ${GREEN}http://127.0.0.1:8000${NC}"
    echo -e "  📚 API Docs:       ${GREEN}http://127.0.0.1:8000/docs${NC}"
    echo -e "  🔍 ReDoc:          ${GREEN}http://127.0.0.1:8000/redoc${NC}"
    echo -e "  ❤️  Health Check:   ${GREEN}http://127.0.0.1:8000/health${NC}"
    echo ""
    echo -e "${CYAN}Frontend Services:${NC}"
    echo -e "  🎨 Web App:        ${GREEN}http://127.0.0.1:5173${NC}"
    echo ""
    echo -e "${YELLOW}Terminal Layout:${NC}"
    echo "  Left Pane:   Backend API (FastAPI + Uvicorn)"
    echo "  Right Pane:  Frontend Dev Server (Vite)"
    echo ""
    echo -e "${BLUE}Controls:${NC}"
    echo "  Press 'Ctrl+B' then 'o' to switch between panes"
    echo "  Press 'Ctrl+B' then 'x' to close a pane"
    echo "  Press 'Ctrl+C' in a pane to stop that service"
    echo "  Type 'exit' to close tmux"
    echo ""
}

# Check if tmux is available
if command -v tmux &> /dev/null; then
    echo -e "${BLUE}Using tmux for terminal management...${NC}"
    echo ""
    
    # Kill existing tmux session if it exists
    tmux kill-session -t flight-tracker 2>/dev/null || true
    
    # Create new tmux session with two panes
    tmux new-session -d -s flight-tracker -x 200 -y 50
    
    # Split the window into left and right panes
    tmux split-window -h -t flight-tracker
    
    # Start backend in left pane
    tmux send-keys -t flight-tracker:0.0 "cd '$SCRIPT_DIR/backend' && source '$SCRIPT_DIR/venv/bin/activate' && python -m uvicorn app.main:app --host 127.0.0.1 --port 8000 --reload" Enter
    
    # Start frontend in right pane
    tmux send-keys -t flight-tracker:0.1 "cd '$SCRIPT_DIR/frontend' && npm run dev" Enter
    
    # Attach to the tmux session
    show_info
    tmux attach-session -t flight-tracker
    
else
    # Fallback: Start in background with subshells
    echo -e "${YELLOW}tmux not found. Starting services in background mode...${NC}"
    echo ""
    
    # Start backend in background
    start_backend > "$SCRIPT_DIR/.logs/backend.log" 2>&1 &
    BACKEND_PID=$!
    echo -e "${GREEN}✅ Backend started (PID: $BACKEND_PID)${NC}"
    echo "   Logs: $SCRIPT_DIR/.logs/backend.log"
    
    # Start frontend in background
    start_frontend > "$SCRIPT_DIR/.logs/frontend.log" 2>&1 &
    FRONTEND_PID=$!
    echo -e "${GREEN}✅ Frontend started (PID: $FRONTEND_PID)${NC}"
    echo "   Logs: $SCRIPT_DIR/.logs/frontend.log"
    
    # Save PIDs to file
    echo "$BACKEND_PID" > "$SCRIPT_DIR/.pids/backend.pid"
    echo "$FRONTEND_PID" > "$SCRIPT_DIR/.pids/frontend.pid"
    
    show_info
    
    # Watch the log files
    echo -e "${BLUE}Showing live logs (Ctrl+C to exit)...${NC}"
    echo ""
    
    # Display logs in real-time
    while true; do
        echo -e "${CYAN}[$(date '+%H:%M:%S')] Backend Status:${NC}"
        tail -5 "$SCRIPT_DIR/.logs/backend.log" 2>/dev/null | sed 's/^/  /'
        echo ""
        echo -e "${CYAN}[$(date '+%H:%M:%S')] Frontend Status:${NC}"
        tail -5 "$SCRIPT_DIR/.logs/frontend.log" 2>/dev/null | sed 's/^/  /'
        echo ""
        sleep 5
    done
fi

################################################################################
