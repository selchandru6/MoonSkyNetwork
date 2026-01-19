#!/bin/bash

################################################################################
# Flight Tracker - Interactive Service Manager
#
# This script provides an interactive menu to manage services
#
# Usage: bash manage.sh
#
################################################################################

# Colors for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"

show_menu() {
    clear
    echo ""
    echo "╔══════════════════════════════════════════════════════════════════╗"
    echo "║                                                                  ║"
    echo "║         🎛️  Flight Tracker - Service Manager                    ║"
    echo "║                                                                  ║"
    echo "╚══════════════════════════════════════════════════════════════════╝"
    echo ""
    echo -e "${CYAN}Services Management:${NC}"
    echo -e "  ${GREEN}1${NC} - Start All Services (Backend + Frontend)"
    echo -e "  ${GREEN}2${NC} - Stop All Services"
    echo -e "  ${GREEN}3${NC} - Restart All Services"
    echo -e "  ${GREEN}4${NC} - Check Services Status"
    echo ""
    echo -e "${CYAN}Backend Only:${NC}"
    echo -e "  ${GREEN}5${NC} - Start Backend Only"
    echo -e "  ${GREEN}6${NC} - Stop Backend Only"
    echo ""
    echo -e "${CYAN}Frontend Only:${NC}"
    echo -e "  ${GREEN}7${NC} - Start Frontend Only"
    echo -e "  ${GREEN}8${NC} - Stop Frontend Only"
    echo ""
    echo -e "${CYAN}Setup:${NC}"
    echo -e "  ${GREEN}9${NC} - Organize Files (Setup Directory Structure)"
    echo -e "  ${GREEN}10${NC} - Setup Frontend"
    echo ""
    echo -e "${CYAN}Utilities:${NC}"
    echo -e "  ${GREEN}11${NC} - View Backend Logs"
    echo -e "  ${GREEN}12${NC} - View Frontend Logs"
    echo -e "  ${GREEN}13${NC} - View Service Documentation"
    echo ""
    echo -e "${RED}  0${NC} - Exit"
    echo ""
    echo -e "${BLUE}═══════════════════════════════════════════════════════════════${NC}"
}

view_backend_logs() {
    clear
    echo -e "${CYAN}Backend Logs:${NC}"
    if [ -f "$SCRIPT_DIR/.logs/backend.log" ]; then
        tail -50 "$SCRIPT_DIR/.logs/backend.log"
        echo ""
        echo -e "${YELLOW}(Showing last 50 lines. Press 'Q' to exit, arrow keys to scroll)${NC}"
        tail -f "$SCRIPT_DIR/.logs/backend.log"
    else
        echo -e "${RED}Backend log file not found.${NC}"
        echo "Logs only available when running in background mode."
        read -p "Press Enter to continue..."
    fi
}

view_frontend_logs() {
    clear
    echo -e "${CYAN}Frontend Logs:${NC}"
    if [ -f "$SCRIPT_DIR/.logs/frontend.log" ]; then
        tail -50 "$SCRIPT_DIR/.logs/frontend.log"
        echo ""
        echo -e "${YELLOW}(Showing last 50 lines. Press 'Q' to exit, arrow keys to scroll)${NC}"
        tail -f "$SCRIPT_DIR/.logs/frontend.log"
    else
        echo -e "${RED}Frontend log file not found.${NC}"
        echo "Logs only available when running in background mode."
        read -p "Press Enter to continue..."
    fi
}

check_status() {
    clear
    bash "$SCRIPT_DIR/status.sh"
    echo ""
    read -p "Press Enter to continue..."
}

run_command() {
    local cmd=$1
    echo ""
    echo -e "${BLUE}Running: ${GREEN}$cmd${NC}"
    echo -e "${BLUE}═══════════════════════════════════════════════════════════════${NC}"
    echo ""
    bash "$SCRIPT_DIR/$cmd"
    echo ""
    read -p "Press Enter to continue..."
}

# Main menu loop
while true; do
    show_menu
    
    read -p "Enter your choice (0-13): " choice
    
    case $choice in
        1)
            run_command "start_all.sh"
            ;;
        2)
            run_command "stop_all.sh"
            ;;
        3)
            run_command "stop_all.sh"
            sleep 2
            run_command "start_all.sh"
            ;;
        4)
            check_status
            ;;
        5)
            run_command "start_backend.sh"
            ;;
        6)
            run_command "stop_backend.sh"
            ;;
        7)
            run_command "start_frontend.sh"
            ;;
        8)
            run_command "stop_frontend.sh"
            ;;
        9)
            run_command "organize_files.sh"
            ;;
        10)
            run_command "setup_frontend.sh"
            ;;
        11)
            view_backend_logs
            ;;
        12)
            view_frontend_logs
            ;;
        13)
            less "$SCRIPT_DIR/SERVICES_README.md"
            ;;
        0)
            echo ""
            echo -e "${GREEN}Thank you for using Flight Tracker! Goodbye! ✈️${NC}"
            echo ""
            exit 0
            ;;
        *)
            echo -e "${RED}Invalid choice. Please try again.${NC}"
            sleep 2
            ;;
    esac
done

################################################################################
