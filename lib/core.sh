#!/bin/bash

export OS_TYPE=""
export PKG_MANAGER=""
export UPDATE_CMD=""
export INSTALL_CMD=""

detect_os() {
    if [ -f /etc/os-release ]; then
        OS_TYPE=$(grep -w "ID" /etc/os-release | cut -d= -f2 | tr -d '"')
        log_event "ENVIRONMENT: Detected OS ID as '$OS_TYPE'."
        
        case "$OS_TYPE" in
            "ubuntu" | "debian")
                PKG_MANAGER="apt"
                UPDATE_CMD="apt update"
                INSTALL_CMD="apt install -y"
            ;;
            "centos" | "rhel" | "ol")
                PKG_MANAGER="yum"
                UPDATE_CMD="yum update -y"
                INSTALL_CMD="yum install -y"
            ;;
            "alpine")
                PKG_MANAGER="apk"
                UPDATE_CMD="apk update"
                INSTALL_CMD="apk add"
            ;;
            "fedora")
                PKG_MANAGER="dnf"
                UPDATE_CMD="dnf update -y"
                INSTALL_CMD="dnf install -y"
            ;;
            "arch")
                PKG_MANAGER="pacman"
                UPDATE_CMD="pacman -Sy"
                INSTALL_CMD="pacman -S --noconfirm"
            ;;
            "opensuse")
                PKG_MANAGER="zypper"
                UPDATE_CMD="zypper update -y"
                INSTALL_CMD="zypper install -y"
            ;;
            "suse")
                PKG_MANAGER="zypper"
                UPDATE_CMD="zypper update -y"
                INSTALL_CMD="zypper install -y"
            ;;
            "freebsd")
                PKG_MANAGER="pkg"
                UPDATE_CMD="pkg update"
                INSTALL_CMD="pkg install -y"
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