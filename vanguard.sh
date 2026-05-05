#!/bin/bash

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
        d) echo "[DATA FLOW] Redirecting to Docker Pipeline...";;
        w) echo "[DATA FLOW] Redirecting to Web Pipeline...";;
        s) echo "[DATA FLOW] Redirecting to Security Pipeline...";;
        h) show_help; exit 0;;
        *) show_help; exit 1;;
    esac
done

if [ $# -eq 0 ]; then
    echo "------------------------------------------------"
    echo "Welcome to Vanguard CLI - Manual Routing Mode"
    echo "------------------------------------------------"
    
    PS3='Select a flow to execute: '
    options=("Docker Setup" "Web Stack Setup" "Security Hardening" "Exit")
    
    select option in "${options[@]}"
    do
        case $option in
            "Docker Setup")
                echo "[DATA FLOW] User selected Docker Pipeline."
                # Function call will go here
                break
            ;;
            "Web Stack Setup")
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
