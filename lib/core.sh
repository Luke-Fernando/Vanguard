#!/bin/bash

export OS_TYPE=""
export PKG_MANAGER=""
export UPDATE_CMD=""
export INSTALL_CMD=""
export REMOVE_CMD=""

detect_os() {
    if [ -f /etc/os-release ]; then
        OS_TYPE=$(grep -w "ID" /etc/os-release | cut -d= -f2 | tr -d '"')
        log_event "ENVIRONMENT: Detected OS ID as '$OS_TYPE'."
        
        case "$OS_TYPE" in
            "ubuntu" | "debian")
                PKG_MANAGER="apt"
                UPDATE_CMD="apt update"
                INSTALL_CMD="apt install -y"
                REMOVE_CMD="apt purge -y"
            ;;
            "centos" | "rhel" | "ol" | "rocky" | "alma")
                PKG_MANAGER="dnf"
                UPDATE_CMD="dnf check-update"
                INSTALL_CMD="dnf install -y"
                REMOVE_CMD="dnf remove -y"
            ;;
            "alpine")
                PKG_MANAGER="apk"
                UPDATE_CMD="apk update"
                INSTALL_CMD="apk add --no-cache"
                REMOVE_CMD="apk del"
            ;;
            "fedora")
                PKG_MANAGER="dnf"
                UPDATE_CMD="dnf upgrade --refresh"
                INSTALL_CMD="dnf install -y"
                REMOVE_CMD="dnf remove -y"
            ;;
            "arch")
                PKG_MANAGER="pacman"
                UPDATE_CMD="pacman -Sy"
                INSTALL_CMD="pacman -S --noconfirm --needed"
                REMOVE_CMD="pacman -Rs --noconfirm"
            ;;
            *)
                echo "Unsupported OS: $OS_TYPE"
                log_event "FATAL: Unsupported OS detected: $OS_TYPE"
                exit 1
            ;;
        esac
        log_event "ENVIRONMENT: Configured for $PKG_MANAGER management."
    else
        echo "[ERROR] Cannot detect OS. /etc/os-release not found."
        echo "[ERROR] Cannot detect OS. /etc/os-release not found."
        exit 1
    fi
}

check_permissions() {
    if [ "$EUID" -ne 0 ]; then
        log_event "PERMISSION DENIED: Script run without root privileges."
        echo "[ERROR] Vanguard requires root privileges. Please run with sudo"
        exit 1
    fi
}

log_event() {
    local message="$1"
    echo "[$(date +'%Y-%m-%d %H:%M:%S')] $message" >> ./logs/vanguard.log
}

is_installed() {
    command -v "$1" &> /dev/null
}