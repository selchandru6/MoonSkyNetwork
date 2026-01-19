#!/bin/bash

################################################################################
# Flight Tracker System - Mac Installation Script
#
# Production-Grade Installation for macOS
#
# This script automates the complete setup of the Flight Tracker system on Mac,
# including:
# - System dependencies (PostgreSQL, Redis)
# - Python virtual environment
# - Backend setup and dependencies
# - Frontend setup and dependencies
# - Database initialization
# - Application startup
# - Monitoring and logging
#
# Usage:
#   chmod +x install_mac.sh
#   ./install_mac.sh
#
# Requirements:
#   - macOS 11.0 or later
#   - Xcode Command Line Tools (will be installed if missing)
#   - Homebrew (will be installed if missing)
#
# Author: Senior Technology Architect
# Version: 1.0.0
# Date: January 2026
################################################################################

set -e  # Exit on error

# Color codes for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'  # No Color

# Script configuration
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(pwd)"
LOG_FILE="${PROJECT_ROOT}/installation.log"
TIMESTAMP=$(date '+%Y%m%d_%H%M%S')

# System configuration
PYTHON_VERSION="3.11"
NODE_VERSION="18"
POSTGRES_VERSION="15"
REDIS_VERSION="7"

################################################################################
# LOGGING FUNCTIONS
################################################################################

log() {
    local level=$1
    shift
    local message="$@"
    local timestamp=$(date '+%Y-%m-%d %H:%M:%S')
    
    echo "[${timestamp}] [${level}] ${message}" | tee -a "${LOG_FILE}"
}

log_info() {
    echo -e "${BLUE}ℹ${NC} $@"
    log "INFO" "$@"
}

log_success() {
    echo -e "${GREEN}✓${NC} $@"
    log "SUCCESS" "$@"
}

log_warning() {
    echo -e "${YELLOW}⚠${NC} $@"
    log "WARNING" "$@"
}

log_error() {
    echo -e "${RED}✗${NC} $@"
    log "ERROR" "$@"
}

print_header() {
    echo ""
    echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${BLUE}$@${NC}"
    echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""
    log "HEADER" "$@"
}

print_section() {
    echo ""
    echo -e "${YELLOW}▶ $@${NC}"
    log "SECTION" "$@"
}

################################################################################
# PREREQUISITE CHECKS
################################################################################

check_prerequisites() {
    print_header "Checking System Prerequisites"
    
    # Check macOS version
    log_info "Checking macOS version..."
    MACOS_VERSION=$(sw_vers -productVersion)
    log_success "macOS version: ${MACOS_VERSION}"
    
    # Check if Xcode Command Line Tools are installed
    print_section "Checking Xcode Command Line Tools"
    if ! command -v xcode-select &> /dev/null; then
        log_warning "Xcode Command Line Tools not found. Installing..."
        xcode-select --install
        
        # Wait for installation
        while ! command -v xcode-select &> /dev/null; do
            log_info "Waiting for Xcode installation..."
            sleep 5
        done
        log_success "Xcode Command Line Tools installed"
    else
        log_success "Xcode Command Line Tools found"
    fi
    
    # Check if Homebrew is installed
    print_section "Checking Homebrew"
    if ! command -v brew &> /dev/null; then
        log_warning "Homebrew not found. Installing..."
        /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
        log_success "Homebrew installed"
    else
        log_success "Homebrew found: $(brew --version)"
    fi
    
    # Check for git
    print_section "Checking Git"
    if ! command -v git &> /dev/null; then
        log_info "Installing Git..."
        brew install git
    fi
    log_success "Git found: $(git --version)"
}

################################################################################
# INSTALL SYSTEM DEPENDENCIES
################################################################################

install_system_dependencies() {
    print_header "Installing System Dependencies"
    
    print_section "Updating Homebrew"
    brew update
    log_success "Homebrew updated"
    
    # Install Python
    print_section "Installing Python ${PYTHON_VERSION}"
    if ! command -v python${PYTHON_VERSION} &> /dev/null; then
        brew install python@${PYTHON_VERSION}
        log_success "Python ${PYTHON_VERSION} installed"
    else
        log_success "Python ${PYTHON_VERSION} already installed"
    fi
    
    # Install Node.js
    print_section "Installing Node.js ${NODE_VERSION}"
    if ! command -v node &> /dev/null; then
        brew install node
        log_success "Node.js installed"
    else
        log_success "Node.js already installed: $(node --version)"
    fi
    
    # Install PostgreSQL
    print_section "Installing PostgreSQL ${POSTGRES_VERSION}"
    if ! command -v postgres &> /dev/null; then
        brew install postgresql@${POSTGRES_VERSION}
        brew services start postgresql@${POSTGRES_VERSION}
        log_success "PostgreSQL ${POSTGRES_VERSION} installed and started"
    else
        log_success "PostgreSQL already installed: $(postgres --version)"
    fi
    
    # Install Redis
    print_section "Installing Redis ${REDIS_VERSION}"
    if ! command -v redis-server &> /dev/null; then
        brew install redis
        brew services start redis
        log_success "Redis installed and started"
    else
        log_success "Redis already installed: $(redis-server --version)"
    fi
    
    # Install other useful tools
    print_section "Installing additional tools"
    brew install curl wget jq docker-compose
    log_success "Additional tools installed"
}

################################################################################
# SETUP PYTHON ENVIRONMENT
################################################################################

setup_python_environment() {
    print_header "Setting Up Python Environment"
    
    print_section "Creating Python virtual environment"
    cd "${PROJECT_ROOT}"
    
    # Create venv
    python${PYTHON_VERSION} -m venv venv
    log_success "Virtual environment created"
    
    # Activate venv
    source venv/bin/activate
    log_success "Virtual environment activated"
    
    # Upgrade pip
    print_section "Upgrading pip"
    pip install --upgrade pip setuptools wheel
    log_success "pip upgraded"
    
    # Install Python dependencies
    print_section "Installing Python dependencies"
    if [ -f "${PROJECT_ROOT}/backend/requirements.txt" ]; then
        pip install -r "${PROJECT_ROOT}/backend/requirements.txt"
        log_success "Backend dependencies installed"
    else
        log_warning "requirements.txt not found"
    fi
}

################################################################################
# SETUP DATABASE
################################################################################

setup_database() {
    print_header "Setting Up PostgreSQL Database"
    
    # Check if PostgreSQL is running
    print_section "Checking PostgreSQL service"
    if ! brew services list | grep -q "postgresql@${POSTGRES_VERSION} *started"; then
        log_info "Starting PostgreSQL service..."
        brew services start postgresql@${POSTGRES_VERSION}
        sleep 2
    fi
    log_success "PostgreSQL service is running"
    
    # Create database
    print_section "Creating flight tracker database"
    
    DB_NAME="flights_db"
    DB_USER="flights_user"
    DB_PASSWORD=${DB_PASSWORD:-"flight_tracker_password_$(date +%s)"}
    
    # Check if database exists
    if ! psql postgres -tAc "SELECT 1 FROM pg_database WHERE datname='${DB_NAME}'" | grep -q 1; then
        log_info "Creating database '${DB_NAME}'..."
        
        # Create user
        psql postgres << EOF
CREATE USER ${DB_USER} WITH PASSWORD '${DB_PASSWORD}';
ALTER ROLE ${DB_USER} CREATEDB;
EOF
        
        # Create database
        psql postgres -c "CREATE DATABASE ${DB_NAME} OWNER ${DB_USER};"
        
        # Enable PostGIS
        psql ${DB_NAME} -c "CREATE EXTENSION postgis;"
        psql ${DB_NAME} -c "CREATE EXTENSION pg_partman;"
        
        log_success "Database '${DB_NAME}' created"
    else
        log_success "Database '${DB_NAME}' already exists"
    fi
    
    # Initialize schema
    print_section "Initializing database schema"
    if [ -f "${PROJECT_ROOT}/init-db.sql" ]; then
        psql ${DB_NAME} -U ${DB_USER} -f "${PROJECT_ROOT}/init-db.sql"
        log_success "Database schema initialized"
    else
        log_warning "init-db.sql not found"
    fi
    
    # Save credentials
    cat > "${PROJECT_ROOT}/.env" << EOF
# Database Configuration
DATABASE_URL=postgresql+asyncpg://${DB_USER}:${DB_PASSWORD}@localhost:5432/${DB_NAME}

# Redis Configuration
REDIS_URL=redis://localhost:6379/0

# OpenSky API Configuration
OPENSKY_USERNAME=${OPENSKY_USERNAME:-""}
OPENSKY_PASSWORD=${OPENSKY_PASSWORD:-""}

# Application Configuration
APP_ENV=production
DEBUG=false
LOG_LEVEL=INFO
API_PORT=8000
WORKERS=4

# CORS Configuration
CORS_ORIGINS=["http://localhost:3000","http://localhost:5173","http://localhost:8000"]

# Retention Configuration
FLIGHT_RETENTION_DAYS=90
EVENT_RETENTION_DAYS=180

# Performance Configuration
INGEST_BATCH_SIZE=500
WEBSOCKET_MAX_CONNECTIONS=1000
EOF
    
    log_success ".env file created"
    log_warning "Credentials saved in .env - KEEP THIS SECURE!"
}

################################################################################
# SETUP REDIS
################################################################################

setup_redis() {
    print_header "Setting Up Redis"
    
    print_section "Checking Redis service"
    if ! brew services list | grep -q "redis *started"; then
        log_info "Starting Redis service..."
        brew services start redis
        sleep 2
    fi
    
    log_success "Redis service is running"
    
    # Test connection
    print_section "Testing Redis connection"
    if redis-cli ping | grep -q "PONG"; then
        log_success "Redis connection successful"
    else
        log_error "Redis connection failed"
        return 1
    fi
}

################################################################################
# SETUP FRONTEND
################################################################################

setup_frontend() {
    print_header "Setting Up Frontend"
    
    if [ ! -d "${PROJECT_ROOT}/frontend" ]; then
        log_warning "Frontend directory not found, skipping frontend setup"
        return
    fi
    
    cd "${PROJECT_ROOT}/frontend"
    
    print_section "Installing Node dependencies"
    npm install
    log_success "Node dependencies installed"
    
    print_section "Creating .env file for frontend"
    cat > .env << EOF
VITE_API_URL=http://localhost:8000
VITE_WS_URL=ws://localhost:8000
VITE_APP_NAME=Flight Tracker
EOF
    log_success "Frontend .env created"
    
    cd "${PROJECT_ROOT}"
}

################################################################################
# CREATE SYSTEMD SERVICES (macOS)
################################################################################

create_launch_agents() {
    print_header "Creating Launch Agents for Services"
    
    local LAUNCH_AGENTS_DIR="${HOME}/Library/LaunchAgents"
    mkdir -p "${LAUNCH_AGENTS_DIR}"
    
    # Backend launch agent
    print_section "Creating backend launch agent"
    cat > "${LAUNCH_AGENTS_DIR}/com.flighttracker.backend.plist" << 'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>Label</key>
    <string>com.flighttracker.backend</string>
    <key>ProgramArguments</key>
    <array>
        <string>/bin/bash</string>
        <string>-c</string>
        <string>cd __PROJECT_ROOT__ && source venv/bin/activate && python -m app.main</string>
    </array>
    <key>RunAtLoad</key>
    <true/>
    <key>StandardOutPath</key>
    <string>__PROJECT_ROOT__/logs/backend.log</string>
    <key>StandardErrorPath</key>
    <string>__PROJECT_ROOT__/logs/backend.error.log</string>
    <key>EnvironmentVariables</key>
    <dict>
        <key>PATH</key>
        <string>/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin</string>
    </dict>
</dict>
</plist>
EOF
    
    # Replace placeholders
    sed -i '' "s|__PROJECT_ROOT__|${PROJECT_ROOT}|g" "${LAUNCH_AGENTS_DIR}/com.flighttracker.backend.plist"
    
    log_success "Backend launch agent created"
}

################################################################################
# INITIALIZE LOGGING
################################################################################

setup_logging() {
    print_header "Setting Up Logging"
    
    # Create logs directory
    mkdir -p "${PROJECT_ROOT}/logs"
    
    # Create log files
    touch "${PROJECT_ROOT}/logs/flight-tracker.log"
    touch "${PROJECT_ROOT}/logs/backend.log"
    touch "${PROJECT_ROOT}/logs/frontend.log"
    touch "${PROJECT_ROOT}/logs/database.log"
    
    # Set permissions
    chmod 644 "${PROJECT_ROOT}/logs/"*.log
    
    log_success "Logging initialized"
    log_success "Log files located in: ${PROJECT_ROOT}/logs/"
}

################################################################################
# HEALTH CHECKS
################################################################################

health_check() {
    print_header "Running Health Checks"
    
    local all_healthy=true
    
    # Check PostgreSQL
    print_section "Checking PostgreSQL"
    if pg_isready -h localhost -U flights_user -d flights_db &> /dev/null; then
        log_success "PostgreSQL is healthy"
    else
        log_error "PostgreSQL connection failed"
        all_healthy=false
    fi
    
    # Check Redis
    print_section "Checking Redis"
    if redis-cli ping | grep -q "PONG"; then
        log_success "Redis is healthy"
    else
        log_error "Redis connection failed"
        all_healthy=false
    fi
    
    # Check Python environment
    print_section "Checking Python environment"
    if [ -d "${PROJECT_ROOT}/venv" ]; then
        log_success "Python virtual environment found"
    else
        log_error "Python virtual environment not found"
        all_healthy=false
    fi
    
    if [ "$all_healthy" = true ]; then
        log_success "All health checks passed!"
        return 0
    else
        log_error "Some health checks failed"
        return 1
    fi
}

################################################################################
# STARTUP INSTRUCTIONS
################################################################################

print_startup_instructions() {
    print_header "Installation Complete!"
    
    cat << 'EOF'

╔════════════════════════════════════════════════════════════════════════════╗
║                    FLIGHT TRACKER SYSTEM READY TO START                   ║
╚════════════════════════════════════════════════════════════════════════════╝

Next Steps:

1. ACTIVATE PYTHON ENVIRONMENT:
   cd PROJECT_ROOT
   source venv/bin/activate

2. START BACKEND SERVICE:
   # Option A: Direct execution
   python -m uvicorn app.main:app --host 0.0.0.0 --port 8000 --reload
   
   # Option B: Using the startup script
   ./scripts/start_backend.sh
   
   # Option C: Using launchctl (runs in background)
   launchctl load ~/Library/LaunchAgents/com.flighttracker.backend.plist

3. START FRONTEND SERVICE (new terminal):
   cd frontend
   npm run dev

4. MONITOR LOGS:
   
   # Backend logs
   tail -f logs/flight-tracker.log
   
   # System logs
   tail -f logs/backend.log
   tail -f logs/backend.error.log

5. ACCESS APPLICATIONS:
   
   Frontend:    http://localhost:5173
   Backend API: http://localhost:8000
   API Docs:    http://localhost:8000/api/docs
   Metrics:     http://localhost:8000/metrics

6. DATABASE MANAGEMENT:
   
   Connect to database:
   psql flights_db -U flights_user
   
   View database status:
   psql flights_db -U flights_user -c "\\dt"

7. REDIS MANAGEMENT:
   
   Open Redis CLI:
   redis-cli
   
   Check Redis info:
   redis-cli info

╔════════════════════════════════════════════════════════════════════════════╗
║                         IMPORTANT INFORMATION                              ║
╚════════════════════════════════════════════════════════════════════════════╝

Configuration Files:
  - .env                      (Application secrets and settings)
  - backend/requirements.txt   (Python dependencies)
  - frontend/package.json      (JavaScript dependencies)
  - init-db.sql              (Database schema)

Database Credentials:
  Username: flights_user
  Database: flights_db
  Password: (stored in .env file)
  
  ⚠️  KEEP .env FILE SECURE - DO NOT COMMIT TO VERSION CONTROL

Useful Commands:

Start all services:
  ./scripts/start_all.sh

Stop all services:
  ./scripts/stop_all.sh

View service status:
  ./scripts/status.sh

View real-time logs:
  ./scripts/monitor_logs.sh

Performance monitoring:
  htop          (System resources)
  redis-cli INFO  (Redis memory usage)
  psql (PostgreSQL connection count)

Common Issues and Solutions:

1. Port Already in Use:
   lsof -i :8000        (Find process on port 8000)
   kill -9 <PID>        (Kill process)

2. Database Connection Error:
   pg_isready -h localhost
   psql flights_db -U flights_user

3. Redis Connection Error:
   redis-cli ping
   brew services restart redis

4. Python Package Issues:
   pip install --upgrade pip
   pip install -r backend/requirements.txt --force-reinstall

5. Node Module Issues:
   rm -rf node_modules package-lock.json
   npm install

Documentation:
  - API Documentation:     http://localhost:8000/api/docs
  - Database Schema:       init-db.sql
  - Configuration Guide:   .env.example
  - Logging:              logs/

Support:
  For issues, check logs/ directory first
  Installation log: installation.log

EOF
}

################################################################################
# CREATE HELPER SCRIPTS
################################################################################

create_helper_scripts() {
    print_header "Creating Helper Scripts"
    
    local SCRIPTS_DIR="${PROJECT_ROOT}/scripts"
    mkdir -p "${SCRIPTS_DIR}"
    
    # Start backend script
    cat > "${SCRIPTS_DIR}/start_backend.sh" << 'EOF'
#!/bin/bash
cd "$(dirname "$0")/.."
source venv/bin/activate
python -m uvicorn app.main:app --host 0.0.0.0 --port 8000
EOF
    chmod +x "${SCRIPTS_DIR}/start_backend.sh"
    
    # Start frontend script
    cat > "${SCRIPTS_DIR}/start_frontend.sh" << 'EOF'
#!/bin/bash
cd "$(dirname "$0")/../frontend"
npm run dev
EOF
    chmod +x "${SCRIPTS_DIR}/start_frontend.sh"
    
    # Monitor logs script
    cat > "${SCRIPTS_DIR}/monitor_logs.sh" << 'EOF'
#!/bin/bash
echo "Monitoring Flight Tracker logs..."
tail -f logs/flight-tracker.log
EOF
    chmod +x "${SCRIPTS_DIR}/monitor_logs.sh"
    
    log_success "Helper scripts created in scripts/"
}

################################################################################
# MAIN INSTALLATION FLOW
################################################################################

main() {
    clear
    
    cat << 'EOF'
╔════════════════════════════════════════════════════════════════════════════╗
║                                                                            ║
║          FLIGHT TRACKER SYSTEM - macOS INSTALLATION SCRIPT                ║
║                                                                            ║
║               Production-Grade Real-Time Flight Tracking                   ║
║                                                                            ║
║                     Author: Senior Technology Architect                    ║
║                              Version: 1.0.0                                ║
║                                                                            ║
╚════════════════════════════════════════════════════════════════════════════╝

EOF
    
    log_info "Installation started at $(date)"
    log_info "Project root: ${PROJECT_ROOT}"
    log_info "Log file: ${LOG_FILE}"
    
    # Run installation steps
    check_prerequisites
    install_system_dependencies
    setup_python_environment
    setup_database
    setup_redis
    setup_frontend
    setup_logging
    create_helper_scripts
    health_check
    
    print_startup_instructions
    
    log_success "Installation completed successfully!"
    log_info "All logs saved to: ${LOG_FILE}"
}

# Run main installation
main "$@"
