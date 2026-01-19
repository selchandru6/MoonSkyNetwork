#!/bin/bash

################################################################################
# Flight Tracker - Stop Backend Script
#
# This script stops the FastAPI backend server
#
# Usage: bash stop_backend.sh
#
################################################################################

echo "╔══════════════════════════════════════════════════════════════════╗"
echo "║                                                                  ║"
echo "║  🛑 Stopping Flight Tracker Backend Server                      ║"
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
if [ -f "$HOME/.flight_tracker/backend.pid" ]; then
    echo -e "${BLUE}Method 1: Stopping using PID file${NC}"
    PID=$(cat "$HOME/.flight_tracker/backend.pid")
    
    if kill -0 "$PID" 2>/dev/null; then
        kill "$PID"
        sleep 1
        echo -e "${GREEN}✅ Backend server stopped (PID: $PID)${NC}"
        rm -f "$HOME/.flight_tracker/backend.pid"
    else
        echo -e "${YELLOW}⚠️  Process not running, cleaning up PID file${NC}"
        rm -f "$HOME/.flight_tracker/backend.pid"
    fi
else
    echo -e "${BLUE}Method 2: Stopping using process search${NC}"
    
    # Find and kill the uvicorn process
    PID=$(pgrep -f "uvicorn.*app.main:app.*8000" | head -1)
    
    if [ -n "$PID" ]; then
        echo "   Found backend process: $PID"
        kill "$PID"
        sleep 1
        
        # Check if it's actually stopped
        if ! kill -0 "$PID" 2>/dev/null; then
            echo -e "${GREEN}✅ Backend server stopped (PID: $PID)${NC}"
        else
            # Force kill if still running
            echo -e "${YELLOW}   Process still running, force killing...${NC}"
            kill -9 "$PID"
            echo -e "${GREEN}✅ Backend server force stopped (PID: $PID)${NC}"
        fi
    else
        echo -e "${YELLOW}⚠️  No backend server found running on port 8000${NC}"
    fi
fi

echo ""
echo -e "${GREEN}═══════════════════════════════════════════════════════════════${NC}"
echo -e "${GREEN}✅ Backend server stopped!${NC}"
echo -e "${GREEN}═══════════════════════════════════════════════════════════════${NC}"
echo ""

# Optional: Check if any Python process is still running
REMAINING=$(pgrep -f "uvicorn" | wc -l)
if [ "$REMAINING" -gt 0 ]; then
    echo -e "${YELLOW}⚠️  Warning: Found $REMAINING uvicorn processes still running${NC}"
    echo "   Run again or manually: pkill -f uvicorn"
fi

################################################################################
