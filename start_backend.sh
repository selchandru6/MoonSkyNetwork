#!/bin/bash

################################################################################
# Flight Tracker - Start Backend Script
#
# This script starts the FastAPI backend server
# Runs on: http://127.0.0.1:8000
# API Docs: http://127.0.0.1:8000/docs
#
# Usage: bash start_backend.sh
#
################################################################################

echo "╔══════════════════════════════════════════════════════════════════╗"
echo "║                                                                  ║"
echo "║  🚀 Starting Flight Tracker Backend Server                      ║"
echo "║                                                                  ║"
echo "╚══════════════════════════════════════════════════════════════════╝"
echo ""

# Colors for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Get the directory where the script is located
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"

# Check if we're in the right directory
if [ ! -d "backend" ]; then
    echo -e "${RED}❌ ERROR: backend folder not found!${NC}"
    echo ""
    echo "Make sure you're in the parent directory that contains 'backend' folder"
    echo "Directory structure should be:"
    echo "  parent/"
    echo "  ├── backend/"
    echo "  │   ├── app/"
    echo "  │   ├── backend_requirements.txt"
    echo "  │   └── ..."
    echo "  └── start_backend.sh"
    exit 1
fi

# Check if virtual environment exists
if [ ! -d "venv" ]; then
    echo -e "${YELLOW}⚠️  Virtual environment not found!${NC}"
    echo ""
    echo "Creating virtual environment..."
    python3 -m venv venv
    if [ $? -eq 0 ]; then
        echo -e "${GREEN}✅ Virtual environment created${NC}"
    else
        echo -e "${RED}❌ Failed to create virtual environment${NC}"
        exit 1
    fi
fi

echo -e "${BLUE}Step 1: Activating virtual environment${NC}"

# Activate virtual environment
source venv/bin/activate

if [ $? -eq 0 ]; then
    echo -e "${GREEN}✅ Virtual environment activated${NC}"
else
    echo -e "${RED}❌ Failed to activate virtual environment${NC}"
    exit 1
fi

echo ""
echo -e "${BLUE}Step 2: Checking Python dependencies${NC}"

# Install dependencies if needed
cd backend

if [ ! -f "backend_requirements.txt" ]; then
    echo -e "${RED}❌ ERROR: backend_requirements.txt not found!${NC}"
    exit 1
fi

echo "   Checking dependencies..."
pip install -q -r backend_requirements.txt 2>/dev/null

if [ $? -eq 0 ]; then
    echo -e "${GREEN}✅ Dependencies installed${NC}"
else
    echo -e "${YELLOW}⚠️  Some dependencies may not have installed, continuing...${NC}"
fi

echo ""
echo -e "${BLUE}Step 3: Checking database connection${NC}"

# Check if PostgreSQL is running
if ! pgrep -x "postgres" > /dev/null; then
    echo -e "${YELLOW}⚠️  PostgreSQL may not be running!${NC}"
    echo "   Start PostgreSQL with: brew services start postgresql"
fi

# Check .env file
if [ ! -f "../.env" ]; then
    echo -e "${YELLOW}⚠️  .env file not found in parent directory!${NC}"
    echo "   Creating default .env..."
    echo "DATABASE_URL=postgresql+asyncpg://flights_user:flight_tracker_secure_password_123@localhost:5432/flights_db" > "../.env"
    echo -e "${GREEN}✅ .env created with default values${NC}"
fi

echo -e "${GREEN}✅ Database configuration checked${NC}"

echo ""
echo -e "${GREEN}═══════════════════════════════════════════════════════════════${NC}"
echo -e "${GREEN}✅ Backend ready to start!${NC}"
echo -e "${GREEN}═══════════════════════════════════════════════════════════════${NC}"
echo ""
echo -e "${YELLOW}Starting FastAPI server...${NC}"
echo ""
echo "Server will run on:"
echo "  🌐 API: http://127.0.0.1:8000"
echo "  📚 Docs: http://127.0.0.1:8000/docs"
echo "  🔍 ReDoc: http://127.0.0.1:8000/redoc"
echo "  ❤️  Health: http://127.0.0.1:8000/health"
echo ""
echo "Press Ctrl+C to stop the server"
echo ""

# Create a PID file for later stopping
mkdir -p ~/.flight_tracker
echo $$ > ~/.flight_tracker/backend.pid

# Start the server with auto-reload
python -m uvicorn app.main:app --host 127.0.0.1 --port 8000 --reload

# Clean up PID file on exit
rm -f ~/.flight_tracker/backend.pid

################################################################################
