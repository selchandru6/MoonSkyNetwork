#!/bin/bash

################################################################################
# Flight Tracker - File Organization Script
# 
# This script organizes flat file structure into proper nested folders:
#   backend_app_main.py → backend/app/main.py
#   backend_app_config.py → backend/app/config.py
#   etc.
#
# Usage: bash organize_files.sh
#
################################################################################

set -e  # Exit on error

echo "╔══════════════════════════════════════════════════════════════════╗"
echo "║                                                                  ║"
echo "║  🚀 Flight Tracker File Organization Script                     ║"
echo "║                                                                  ║"
echo "║  This will organize your files into proper folder structure     ║"
echo "║                                                                  ║"
echo "╚══════════════════════════════════════════════════════════════════╝"
echo ""

# Colors for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# Check if files exist
if [ ! -f "backend_requirements.txt" ]; then
    echo -e "${RED}❌ ERROR: backend_requirements.txt not found in current directory!${NC}"
    echo "   Make sure you're in the folder with backend_app_main.py and other files"
    exit 1
fi

echo -e "${YELLOW}Step 1: Fixing pyjwt version in backend_requirements.txt${NC}"
echo "   Changing pyjwt==2.8.1 to pyjwt==2.10.1..."

# Fix pyjwt version
if grep -q "pyjwt==2.8.1" backend_requirements.txt; then
    sed -i '' 's/pyjwt==2.8.1/pyjwt==2.10.1/g' backend_requirements.txt
    echo -e "${GREEN}   ✅ Fixed pyjwt version${NC}"
else
    echo -e "${YELLOW}   ℹ️  pyjwt version already correct or not found${NC}"
fi

echo ""
echo -e "${YELLOW}Step 2: Creating folder structure${NC}"
echo "   Creating: backend/app/utils/ and backend/app/services/"

# Create folder structure
mkdir -p backend/app/utils
mkdir -p backend/app/services

echo -e "${GREEN}   ✅ Folders created${NC}"

echo ""
echo -e "${YELLOW}Step 3: Creating __init__.py files (Python packages)${NC}"

# Create __init__.py files
touch backend/__init__.py
touch backend/app/__init__.py
touch backend/app/utils/__init__.py
touch backend/app/services/__init__.py

echo -e "${GREEN}   ✅ __init__.py files created${NC}"

echo ""
echo -e "${YELLOW}Step 4: Moving files to correct locations${NC}"

# Move files with error checking
move_file() {
    if [ -f "$1" ]; then
        mv "$1" "$2"
        echo -e "${GREEN}   ✅ Moved: $1 → $2${NC}"
    else
        echo -e "${YELLOW}   ⚠️  File not found: $1 (skipping)${NC}"
    fi
}

move_file "backend_app_main.py" "backend/app/main.py"
move_file "backend_app_config.py" "backend/app/config.py"
move_file "backend_app_utils_logger.py" "backend/app/utils/logger.py"
move_file "backend_services_ingest_service.py" "backend/app/services/ingest_service.py"
move_file "backend_requirements.txt" "backend/backend_requirements.txt"

echo ""
echo -e "${YELLOW}Step 5: Verifying folder structure${NC}"
echo ""

# Display the structure
if [ -d "backend/app" ]; then
    echo "Final structure:"
    echo ""
    find backend -type f -name "*.py" | sort | sed 's/^/  /'
    echo ""
    echo -e "${GREEN}✅ All done! Folder structure organized correctly!${NC}"
    echo ""
    echo "Next steps:"
    echo "  1. cd backend"
    echo "  2. pip install -r backend_requirements.txt"
    echo "  3. python -m uvicorn app.main:app --port 8000"
    echo ""
else
    echo -e "${RED}❌ ERROR: Something went wrong. backend/app folder not found!${NC}"
    exit 1
fi

################################################################################
