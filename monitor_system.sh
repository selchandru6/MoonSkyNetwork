#!/bin/bash

################################################################################
# Flight Tracker System - Comprehensive Monitoring Script
#
# Purpose:
# - Monitor system health in real-time
# - Display status of all components
# - Provide performance metrics
# - Alert on issues
#
# Usage:
#   chmod +x monitor_system.sh
#   ./monitor_system.sh              # One-time status check
#   ./monitor_system.sh --watch      # Continuous monitoring
#   ./monitor_system.sh --logs       # Follow all logs
#   ./monitor_system.sh --health     # Detailed health check
#
# Author: Senior Technology Architect
# Version: 1.0.0
################################################################################

set -e

# Color codes
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m'

# Configuration
PROJECT_ROOT="${1:-.}"
UPDATE_INTERVAL=5  # seconds
COMMAND="${2:--status}"
TIMESTAMP=$(date '+%Y-%m-%d %H:%M:%S')

# ============================================================================
# HELPER FUNCTIONS
# ============================================================================

print_header() {
    clear
    echo -e "${BLUE}╔════════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${BLUE}║  FLIGHT TRACKER SYSTEM - MONITORING DASHBOARD                 ║${NC}"
    echo -e "${BLUE}╚════════════════════════════════════════════════════════════════╝${NC}"
    echo ""
    echo "Timestamp: $(date '+%Y-%m-%d %H:%M:%S')"
    echo ""
}

print_section() {
    echo -e "${CYAN}▶ $1${NC}"
}

status_ok() {
    echo -e "${GREEN}✓${NC} $1"
}

status_warning() {
    echo -e "${YELLOW}⚠${NC} $1"
}

status_error() {
    echo -e "${RED}✗${NC} $1"
}

print_table_header() {
    printf "%-30s %-20s %s\n" "$1" "$2" "$3"
    printf "%-30s %-20s %s\n" "$(echo $1 | sed 's/./-/g')" "$(echo $2 | sed 's/./-/g')" "$(echo $3 | sed 's/./-/g')"
}

# ============================================================================
# SYSTEM HEALTH CHECKS
# ============================================================================

check_backend() {
    print_section "Backend Service (FastAPI)"
    
    # Check if process is running
    if pgrep -f "uvicorn.*app.main" > /dev/null; then
        status_ok "Process running"
    else
        status_error "Process NOT running"
        return 1
    fi
    
    # Check API health
    if curl -s http://localhost:8000/health > /dev/null 2>&1; then
        HTTP_CODE=$(curl -s -o /dev/null -w "%{http_code}" http://localhost:8000/health)
        if [ "$HTTP_CODE" = "200" ]; then
            status_ok "Health check: OK (HTTP $HTTP_CODE)"
        else
            status_warning "Health check: WARNING (HTTP $HTTP_CODE)"
        fi
    else
        status_error "Health check: FAILED (connection refused)"
        return 1
    fi
    
    # Check API readiness
    READY=$(curl -s http://localhost:8000/ready 2>/dev/null | grep -o '"ready":[^,]*' | cut -d: -f2)
    if [ "$READY" = "true" ]; then
        status_ok "Readiness probe: READY"
    else
        status_warning "Readiness probe: NOT READY"
    fi
    
    # Get process info
    PID=$(pgrep -f "uvicorn.*app.main" | head -1)
    if [ -n "$PID" ]; then
        CPU=$(ps -p $PID -o %cpu=)
        MEM=$(ps -p $PID -o %mem=)
        RSS=$(ps -p $PID -o rss= | awk '{printf "%.0f MB", $1/1024}')
        status_ok "PID: $PID | CPU: ${CPU}% | Memory: ${MEM}% (${RSS})"
    fi
    
    echo ""
}

check_frontend() {
    print_section "Frontend Service (React/Vite)"
    
    # Check if Node process is running
    if pgrep -f "node.*vite" > /dev/null || pgrep -f "npm.*dev" > /dev/null; then
        status_ok "Process running"
    else
        status_warning "Process NOT running (optional for API-only)"
        return 0
    fi
    
    # Check if server is responding
    if curl -s http://localhost:5173 > /dev/null 2>&1; then
        HTTP_CODE=$(curl -s -o /dev/null -w "%{http_code}" http://localhost:5173)
        status_ok "Server responding (HTTP $HTTP_CODE)"
    else
        status_warning "Server NOT responding on port 5173"
    fi
    
    # Get process info
    PID=$(pgrep -f "node.*vite" | head -1)
    if [ -n "$PID" ]; then
        CPU=$(ps -p $PID -o %cpu=)
        MEM=$(ps -p $PID -o %mem=)
        status_ok "PID: $PID | CPU: ${CPU}% | Memory: ${MEM}%"
    fi
    
    echo ""
}

check_postgresql() {
    print_section "PostgreSQL Database"
    
    # Check service status
    if brew services list 2>/dev/null | grep -q "postgresql.*started"; then
        status_ok "Service: RUNNING"
    else
        status_error "Service: NOT RUNNING"
        return 1
    fi
    
    # Check connectivity
    if pg_isready -h localhost > /dev/null 2>&1; then
        status_ok "Connectivity: OK"
    else
        status_error "Connectivity: FAILED"
        return 1
    fi
    
    # Get database statistics
    if psql -U flights_user flights_db -c "SELECT 1" > /dev/null 2>&1; then
        # Table row counts
        FLIGHT_STATES=$(psql -U flights_user flights_db -tAc "SELECT COUNT(*) FROM flight_states" 2>/dev/null || echo "0")
        AIRCRAFT=$(psql -U flights_user flights_db -tAc "SELECT COUNT(*) FROM aircraft" 2>/dev/null || echo "0")
        
        status_ok "Flight States: $FLIGHT_STATES records"
        status_ok "Aircraft: $AIRCRAFT records"
        
        # Database size
        DB_SIZE=$(psql -U flights_user flights_db -tAc "SELECT pg_size_pretty(pg_database_size('flights_db'))" 2>/dev/null)
        status_ok "Database Size: $DB_SIZE"
        
        # Connection count
        CONNECTIONS=$(psql -U flights_user flights_db -tAc "SELECT COUNT(*) FROM pg_stat_activity" 2>/dev/null)
        status_ok "Active Connections: $CONNECTIONS"
    else
        status_error "Cannot connect to database"
        return 1
    fi
    
    echo ""
}

check_redis() {
    print_section "Redis Cache"
    
    # Check service status
    if brew services list 2>/dev/null | grep -q "redis.*started"; then
        status_ok "Service: RUNNING"
    else
        status_error "Service: NOT RUNNING"
        return 1
    fi
    
    # Check connectivity
    if redis-cli ping > /dev/null 2>&1; then
        PONG=$(redis-cli ping)
        status_ok "Connectivity: OK (PONG: $PONG)"
    else
        status_error "Connectivity: FAILED"
        return 1
    fi
    
    # Get Redis statistics
    INFO=$(redis-cli info 2>/dev/null)
    
    USED_MEMORY=$(echo "$INFO" | grep "used_memory_human" | cut -d: -f2 | tr -d '\r')
    MAX_MEMORY=$(redis-cli CONFIG GET maxmemory 2>/dev/null | tail -1)
    
    status_ok "Memory Used: $USED_MEMORY"
    [ -n "$MAX_MEMORY" ] && status_ok "Max Memory: $MAX_MEMORY"
    
    CONNECTED_CLIENTS=$(echo "$INFO" | grep "connected_clients" | cut -d: -f2 | tr -d '\r')
    status_ok "Connected Clients: $CONNECTED_CLIENTS"
    
    # Key count
    KEY_COUNT=$(redis-cli dbsize 2>/dev/null | grep "keys" | grep -oE '[0-9]+')
    status_ok "Total Keys: $KEY_COUNT"
    
    echo ""
}

check_disk_space() {
    print_section "Disk Space"
    
    DISK_USAGE=$(df -h / | tail -1 | awk '{print $5}' | sed 's/%//')
    DISK_USED=$(df -h / | tail -1 | awk '{print $3}')
    DISK_TOTAL=$(df -h / | tail -1 | awk '{print $2}')
    
    if [ "$DISK_USAGE" -lt 80 ]; then
        status_ok "Disk Usage: ${DISK_USED} / ${DISK_TOTAL} (${DISK_USAGE}%)"
    elif [ "$DISK_USAGE" -lt 90 ]; then
        status_warning "Disk Usage: ${DISK_USED} / ${DISK_TOTAL} (${DISK_USAGE}%)"
    else
        status_error "Disk Usage: ${DISK_USED} / ${DISK_TOTAL} (${DISK_USAGE}%) - CRITICAL"
    fi
    
    # Log directory size
    if [ -d "logs" ]; then
        LOG_SIZE=$(du -sh logs 2>/dev/null | awk '{print $1}')
        status_ok "Log Directory Size: $LOG_SIZE"
    fi
    
    echo ""
}

check_system_resources() {
    print_section "System Resources"
    
    # Memory
    MEMORY=$(vm_stat 2>/dev/null | grep "Pages free" | awk '{print $3}' | tr -d '.')
    MEMORY_MB=$((MEMORY / 256))
    status_ok "Free Memory: ${MEMORY_MB} MB"
    
    # Load average
    LOAD=$(uptime | awk -F'load average:' '{print $2}')
    status_ok "Load Average: $LOAD"
    
    # CPU temperature (if available)
    if command -v istats &> /dev/null; then
        TEMP=$(istats cpu temp 2>/dev/null | grep "Core" | head -1 | awk '{print $NF}')
        status_ok "CPU Temperature: $TEMP"
    fi
    
    echo ""
}

check_logs() {
    print_section "Recent Errors in Logs"
    
    if [ ! -d "logs" ]; then
        status_warning "Log directory not found"
        return
    fi
    
    # Check for errors
    ERROR_COUNT=$(grep -c '"level":"ERROR"' logs/flight-tracker.log 2>/dev/null || echo "0")
    WARN_COUNT=$(grep -c '"level":"WARNING"' logs/flight-tracker.log 2>/dev/null || echo "0")
    
    status_ok "Errors: $ERROR_COUNT"
    status_ok "Warnings: $WARN_COUNT"
    
    # Show last error
    if [ "$ERROR_COUNT" -gt "0" ]; then
        echo ""
        status_warning "Last error:"
        grep '"level":"ERROR"' logs/flight-tracker.log 2>/dev/null | tail -1 | jq '.message' 2>/dev/null || tail -1 logs/flight-tracker.log
    fi
    
    echo ""
}

# ============================================================================
# API METRICS
# ============================================================================

check_api_metrics() {
    print_section "API Metrics"
    
    # Check metrics endpoint
    METRICS=$(curl -s http://localhost:8000/metrics 2>/dev/null | grep -E "^flight_|^active_|^http_" || echo "No metrics available")
    
    # Parse specific metrics
    if [ -n "$METRICS" ]; then
        FLIGHTS_INGESTED=$(echo "$METRICS" | grep "flight_states_ingested_total" | head -1 | grep -oE '[0-9]+' | head -1)
        ACTIVE_FLIGHTS=$(echo "$METRICS" | grep "active_flights_count" | grep -oE '[0-9]+' | head -1)
        
        [ -n "$FLIGHTS_INGESTED" ] && status_ok "Total Flights Ingested: $FLIGHTS_INGESTED"
        [ -n "$ACTIVE_FLIGHTS" ] && status_ok "Active Flights: $ACTIVE_FLIGHTS"
    fi
    
    echo ""
}

# ============================================================================
# CONNECTIVITY TEST
# ============================================================================

check_connectivity() {
    print_section "Network Connectivity"
    
    # Backend
    if curl -s http://localhost:8000/health > /dev/null 2>&1; then
        status_ok "Backend (http://localhost:8000): OK"
    else
        status_error "Backend (http://localhost:8000): FAILED"
    fi
    
    # Frontend
    if curl -s http://localhost:5173 > /dev/null 2>&1; then
        status_ok "Frontend (http://localhost:5173): OK"
    else
        status_warning "Frontend (http://localhost:5173): NOT RESPONDING"
    fi
    
    # OpenSky API
    if curl -s https://opensky-api.org > /dev/null 2>&1; then
        status_ok "OpenSky API: OK"
    else
        status_error "OpenSky API: UNREACHABLE"
    fi
    
    echo ""
}

# ============================================================================
# SUMMARY
# ============================================================================

print_summary() {
    echo -e "${BLUE}╔════════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${BLUE}║ SUMMARY                                                        ║${NC}"
    echo -e "${BLUE}╚════════════════════════════════════════════════════════════════╝${NC}"
    
    local all_ok=true
    
    # Check each component
    pgrep -f "uvicorn.*app.main" > /dev/null || all_ok=false
    pg_isready -h localhost > /dev/null 2>&1 || all_ok=false
    redis-cli ping > /dev/null 2>&1 || all_ok=false
    
    if [ "$all_ok" = true ]; then
        status_ok "ALL SYSTEMS OPERATIONAL"
    else
        status_error "SOME SYSTEMS DOWN - CHECK ABOVE"
    fi
    
    echo ""
}

# ============================================================================
# DISPLAY LOGS
# ============================================================================

show_logs() {
    echo "Following all logs (Ctrl+C to stop)..."
    echo ""
    tail -f logs/flight-tracker.log logs/backend.log logs/backend.error.log 2>/dev/null | \
    while IFS= read -r line; do
        echo "[$(date '+%H:%M:%S')] $line"
    done
}

# ============================================================================
# WATCH MODE
# ============================================================================

watch_mode() {
    while true; do
        print_header
        
        check_backend
        check_frontend
        check_postgresql
        check_redis
        check_disk_space
        check_system_resources
        check_logs
        check_api_metrics
        check_connectivity
        print_summary
        
        echo ""
        echo "Next update in $UPDATE_INTERVAL seconds... (Ctrl+C to exit)"
        sleep $UPDATE_INTERVAL
    done
}

# ============================================================================
# HELP
# ============================================================================

show_help() {
    cat << 'EOF'

Flight Tracker System - Monitoring Script

Usage:
    ./monitor_system.sh [COMMAND]

Commands:
    --status        Show current system status (default)
    --watch         Continuous monitoring (updates every 5 seconds)
    --logs          Follow application logs
    --health        Detailed health check
    --help          Show this help message

Examples:
    ./monitor_system.sh                 # One-time status check
    ./monitor_system.sh --watch         # Continuous monitoring
    ./monitor_system.sh --logs          # Follow logs
    
Key Metrics:
    - Backend service status
    - Frontend service status
    - PostgreSQL connectivity & size
    - Redis connectivity & memory
    - System disk space
    - System resources (CPU, memory, load)
    - Recent errors and warnings
    - API metrics
    - Network connectivity

Colors:
    ✓ (Green)  = OK / Working
    ⚠ (Yellow) = Warning / Issue
    ✗ (Red)    = Error / Critical

EOF
}

# ============================================================================
# MAIN
# ============================================================================

case "$COMMAND" in
    --watch)
        watch_mode
        ;;
    --logs)
        show_logs
        ;;
    --health)
        print_header
        check_backend
        check_postgresql
        check_redis
        check_connectivity
        print_summary
        ;;
    --help)
        show_help
        ;;
    *)
        print_header
        check_backend
        check_frontend
        check_postgresql
        check_redis
        check_disk_space
        check_system_resources
        check_logs
        check_api_metrics
        check_connectivity
        print_summary
        ;;
esac
