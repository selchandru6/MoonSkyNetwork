#!/bin/bash

################################################################################
# Flight Tracker - Stop Frontend Script
#
# This script stops the Vue.js frontend development server
#
# Usage: bash stop_frontend.sh
#
################################################################################

echo "╔══════════════════════════════════════════════════════════════════╗"
echo "║                                                                  ║"
echo "║  🛑 Stopping Flight Tracker Frontend Server                     ║"
echo "║                                                                  ║"
echo "╚══════════════════════════════════════════════════════════════════╝"
echo ""

# Colors for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Method 1: Using PID file
if [ -f "$HOME/.flight_tracker/frontend.pid" ]; then
    echo -e "${BLUE}Method 1: Stopping using PID file${NC}"
    PID=$(cat "$HOME/.flight_tracker/frontend.pid")
    
    if kill -0 "$PID" 2>/dev/null; then
        kill "$PID"
        sleep 1
        echo -e "${GREEN}✅ Frontend server stopped (PID: $PID)${NC}"
        rm -f "$HOME/.flight_tracker/frontend.pid"
    else
        echo -e "${YELLOW}⚠️  Process not running, cleaning up PID file${NC}"
        rm -f "$HOME/.flight_tracker/frontend.pid"
    fi
else
    echo -e "${BLUE}Method 2: Stopping using process search${NC}"
    
    # Find and kill the vite/node process on port 5173
    PID=$(lsof -ti:5173 2>/dev/null | head -1)
    
    if [ -n "$PID" ]; then
        echo "   Found frontend process: $PID"
        kill "$PID"
        sleep 1
        
        # Check if it's actually stopped
        if ! kill -0 "$PID" 2>/dev/null; then
            echo -e "${GREEN}✅ Frontend server stopped (PID: $PID)${NC}"
        else
            # Force kill if still running
            echo -e "${YELLOW}   Process still running, force killing...${NC}"
            kill -9 "$PID"
            echo -e "${GREEN}✅ Frontend server force stopped (PID: $PID)${NC}"
        fi
    else
        echo -e "${YELLOW}⚠️  No frontend server found running on port 5173${NC}"
    fi
fi

echo ""
echo -e "${GREEN}═══════════════════════════════════════════════════════════════${NC}"
echo -e "${GREEN}✅ Frontend server stopped!${NC}"
echo -e "${GREEN}═══════════════════════════════════════════════════════════════${NC}"
echo ""

# Optional: Check if any Node process is still running
REMAINING=$(lsof -ti:5173 2>/dev/null | wc -l)
if [ "$REMAINING" -gt 0 ]; then
    echo -e "${YELLOW}⚠️  Warning: Port 5173 still in use${NC}"
    echo "   Run again or manually: kill -9 \$(lsof -ti:5173)"
fi

################################################################################
