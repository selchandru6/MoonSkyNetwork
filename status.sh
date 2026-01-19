#!/bin/bash

################################################################################
# Flight Tracker - Check Services Status
#
# This script checks if backend and frontend services are running
#
# Usage: bash status.sh
#
################################################################################

# Colors for output
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo "╔══════════════════════════════════════════════════════════════════╗"
echo "║                                                                  ║"
echo "║  📊 Flight Tracker - Services Status                            ║"
echo "║                                                                  ║"
echo "╚══════════════════════════════════════════════════════════════════╝"
echo ""

SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"

check_port() {
    local port=$1
    local service=$2
    
    if lsof -Pi :$port -sTCP:LISTEN -t >/dev/null 2>&1; then
        echo -e "${GREEN}✅ $service${NC} is ${GREEN}RUNNING${NC} on port ${GREEN}$port${NC}"
        return 0
    else
        echo -e "${RED}❌ $service${NC} is ${RED}NOT RUNNING${NC}"
        return 1
    fi
}

check_url() {
    local url=$1
    local service=$2
    
    if curl -s "$url" > /dev/null 2>&1; then
        echo -e "${GREEN}✅ $service${NC} is ${GREEN}RESPONSIVE${NC} at ${GREEN}$url${NC}"
        return 0
    else
        echo -e "${YELLOW}⚠️  $service${NC} is not responding at ${YELLOW}$url${NC}"
        return 1
    fi
}

echo -e "${BLUE}Checking Services...${NC}"
echo ""

# Check Backend
echo -e "${BLUE}Backend Services:${NC}"
check_port 8000 "FastAPI Backend"
check_url "http://127.0.0.1:8000/health" "Health Check"
echo ""

# Check Frontend
echo -e "${BLUE}Frontend Services:${NC}"
check_port 5173 "Vite Frontend"
check_url "http://127.0.0.1:5173" "Frontend App"
echo ""

# Check tmux session
echo -e "${BLUE}Terminal Session:${NC}"
if tmux list-sessions 2>/dev/null | grep -q "flight-tracker"; then
    echo -e "${GREEN}✅ tmux session${NC} 'flight-tracker' is ${GREEN}ACTIVE${NC}"
else
    echo -e "${YELLOW}⚠️  tmux session${NC} 'flight-tracker' is not running"
fi
echo ""

# Show URLs
echo -e "${BLUE}═══════════════════════════════════════════════════════════════${NC}"
echo -e "${BLUE}Access Points:${NC}"
echo -e "${BLUE}═══════════════════════════════════════════════════════════════${NC}"
echo -e "  🎨 Frontend:     ${GREEN}http://127.0.0.1:5173${NC}"
echo -e "  🌐 Backend API:  ${GREEN}http://127.0.0.1:8000${NC}"
echo -e "  📚 API Docs:     ${GREEN}http://127.0.0.1:8000/docs${NC}"
echo -e "  ❤️  Health Check: ${GREEN}http://127.0.0.1:8000/health${NC}"
echo ""

################################################################################
