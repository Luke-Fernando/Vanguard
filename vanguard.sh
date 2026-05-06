#!/bin/bash
# shellcheck disable=SC1091
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

source "$SCRIPT_DIR/lib/core.sh"
source "$SCRIPT_DIR/lib/docker.sh"

check_permissions
detect_os

log_event "Vanguard session started on $OS_TYPE"

show_help() {
    echo "Vanguard CLI - Automated Cloud Provisioning"
    echo "Usage: ./vanguard.sh [FLAGS]"
    echo "  -d    Flow: Install Docker & Compose"
    echo "  -w    Flow: Install Web Stack (Nginx/SSL)"
    echo "  -s    Flow: Execute Security Hardening"
    echo "  -h    Display this help menu"
}

while getopts "dwsh" option; do
    case "$option" in
        d)
            log_event "Routing: Flag -d detected. Starting Docker Pipeline."
            install_docker
            break
        ;;
        w)
            log_event "Routing: Flag -w detected. Starting Web Pipeline."
            echo "[DATA FLOW] Redirecting to Web Pipeline..."
        ;;
        s)
            log_event "Routing: Flag -s detected. Starting Security Pipeline."
            echo "[DATA FLOW] Redirecting to Security Pipeline..."
        ;;
        h) show_help; exit 0;;
        *) show_help; exit 1;;
    esac
done

if [ $# -eq 0 ]; then
    log_event "Routing: No flags provided. Entering Interactive Mode."
    echo "------------------------------------------------"
    echo "Welcome to Vanguard CLI - Manual Routing Mode"
    echo "------------------------------------------------"
    
    PS3='Select a flow to execute: '
    options=("Docker Setup" "Web Stack Setup" "Security Hardening" "Exit")
    
    select option in "${options[@]}"
    do
        case $option in
            "Docker Setup")
                log_event "User Choice: Docker Setup selected."
                install_docker
                break
            ;;
            "Web Stack Setup")
                log_event "User Choice: Web Stack selected."
                echo "[DATA FLOW] User selected Web Pipeline."
                # Function call will go here
                break
            ;;
            "Security Hardening")
                echo "[DATA FLOW] User selected Security Pipeline."
                # Function call will go here
                break
            ;;
            "Exit")
                echo "Exiting Vanguard."
                exit 0
            ;;
            *) echo "Invalid option $REPLY";;
        esac
    done
fi
