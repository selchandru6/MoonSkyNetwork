#!/bin/bash

################################################################################
# Flight Tracker - Start Frontend Script
#
# This script starts the Vue.js frontend development server
# Runs on: http://127.0.0.1:5173
#
# Prerequisites:
#   - Node.js installed (npm)
#   - frontend/ folder with src/, package.json, etc.
#   - npm dependencies installed (run: npm install)
#
# Usage: bash start_frontend.sh
#
################################################################################

echo "╔══════════════════════════════════════════════════════════════════╗"
echo "║                                                                  ║"
echo "║  🚀 Starting Flight Tracker Frontend Server                     ║"
echo "║                                                                  ║"
echo "╚══════════════════════════════════════════════════════════════════╝"
echo ""

# Colors for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Check if frontend folder exists
if [ ! -d "frontend" ]; then
    echo -e "${RED}❌ ERROR: frontend folder not found!${NC}"
    echo ""
    echo "Directory structure should be:"
    echo "  parent/"
    echo "  ├── backend/"
    echo "  ├── frontend/"
    echo "  │   ├── src/"
    echo "  │   ├── public/"
    echo "  │   ├── package.json"
    echo "  │   └── vite.config.js"
    echo "  └── start_frontend.sh"
    echo ""
    echo "If you don't have the frontend files yet:"
    echo "  1. Request frontend files from the project"
    echo "  2. Extract/place them in 'frontend/' folder"
    echo "  3. Run: npm install (in frontend folder)"
    echo "  4. Then run this script again"
    exit 1
fi

# Check if package.json exists
if [ ! -f "frontend/package.json" ]; then
    echo -e "${RED}❌ ERROR: package.json not found in frontend folder!${NC}"
    echo ""
    echo "Make sure frontend folder has:"
    echo "  - package.json"
    echo "  - src/ folder"
    echo "  - vite.config.js"
    exit 1
fi

echo -e "${BLUE}Step 1: Checking Node.js${NC}"

# Check if Node is installed
if ! command -v node &> /dev/null; then
    echo -e "${RED}❌ ERROR: Node.js not found!${NC}"
    echo ""
    echo "Install Node.js with:"
    echo "  brew install node"
    exit 1
fi

NODE_VERSION=$(node --version)
echo -e "${GREEN}✅ Node.js ${NODE_VERSION} installed${NC}"

# Check if npm is installed
if ! command -v npm &> /dev/null; then
    echo -e "${RED}❌ ERROR: npm not found!${NC}"
    exit 1
fi

NPM_VERSION=$(npm --version)
echo -e "${GREEN}✅ npm ${NPM_VERSION} installed${NC}"

echo ""
echo -e "${BLUE}Step 2: Navigate to frontend folder${NC}"

cd frontend

echo -e "${GREEN}✅ In frontend directory${NC}"

echo ""
echo -e "${BLUE}Step 3: Checking npm dependencies${NC}"

if [ ! -d "node_modules" ]; then
    echo -e "${YELLOW}⚠️  node_modules not found!${NC}"
    echo ""
    echo "Installing dependencies (this may take a minute)..."
    npm install
    
    if [ $? -eq 0 ]; then
        echo -e "${GREEN}✅ Dependencies installed${NC}"
    else
        echo -e "${RED}❌ Failed to install dependencies${NC}"
        exit 1
    fi
else
    echo -e "${GREEN}✅ Dependencies already installed${NC}"
fi

echo ""
echo -e "${GREEN}═══════════════════════════════════════════════════════════════${NC}"
echo -e "${GREEN}✅ Frontend ready to start!${NC}"
echo -e "${GREEN}═══════════════════════════════════════════════════════════════${NC}"
echo ""
echo -e "${YELLOW}Starting Vite development server...${NC}"
echo ""
echo "Frontend will run on:"
echo "  🌐 URL: http://127.0.0.1:5173"
echo "  📡 Backend API: http://127.0.0.1:8000"
echo ""
echo "Press Ctrl+C to stop the server"
echo ""

# Create a PID file for later stopping
mkdir -p ~/.flight_tracker
echo $$ > ~/.flight_tracker/frontend.pid

# Start the dev server
npm run dev

# Clean up PID file on exit
rm -f ~/.flight_tracker/frontend.pid

################################################################################
