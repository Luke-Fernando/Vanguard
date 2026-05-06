#!/bin/bash


prep_docker_env() {
    log_event "CLEANUP: Removing potential conflicting Docker packages."
    echo "Removing conflicting Docker packages..."
    
    case "$OS_TYPE" in
        "ubuntu" | "debian")
            $REMOVE_CMD docker.io docker-compose docker-doc podman-docker containerd runc >> ./logs/vanguard.log 2>&1 || true
        ;;
        "centos" | "rhel" | "fedora" | "ol" | "rocky" | "alma")
            $REMOVE_CMD docker docker-client docker-client-latest docker-common docker-latest docker-latest-logrotate docker-logrotate docker-engine >> ./logs/vanguard.log 2>&1 || true
        ;;
        "alpine")
            $REMOVE_CMD docker docker-compose >> ./logs/vanguard.log 2>&1 || true
        ;;
    esac
}

setup_docker_debian() {
    echo "Installing Docker for Debian..."
    
    log_event "REPO: Setting up official Docker GPG keys and Repo for Debian-based."
    
    $PKG_MANAGER update && $PKG_MANAGER install -y ca-certificates curl
    
    install -m 0755 -d /etc/apt/keyrings
    curl -fsSL https://download.docker.com/linux/$OS_TYPE/gpg -o /etc/apt/keyrings/docker.asc
    chmod a+r /etc/apt/keyrings/docker.asc
    
    tee /etc/apt/sources.list.d/docker.sources <<EOF
Types: deb
URIs: https://download.docker.com/linux/$OS_TYPE
Suites: $(. /etc/os-release && echo "$VERSION_CODENAME")
Components: stable
Architectures: $(dpkg --print-architecture)
Signed-By: /etc/apt/keyrings/docker.asc
EOF
    
    $UPDATE_CMD 2>&1 | tee -a ./logs/vanguard.log
}

setup_docker_fedora() {
    echo "Installing Docker for Fedora..."
    
    $INSTALL_CMD dnf-plugins-core 2>&1 | tee -a ./logs/vanguard.log
    dnf config-manager --add-repo https://download.docker.com/linux/$OS_TYPE/docker-ce.repo >> ./logs/vanguard.log 2>&1
}


install_docker() {
    log_event "EXECUTION: Starting Docker installation flow."
    echo "Starting Docker installation..."
    
    if is_installed "docker"; then
        echo "Docker is already installed. Skipping to service check."
        log_event "CHECK: Docker already exists on system."
    else
        echo "Updating system repositories..."
        $UPDATE_CMD 2>&1 | tee -a ./logs/vanguard.log
        
        prep_docker_env
        
        case "$OS_TYPE" in
            "ubuntu" | "debian") setup_docker_repo_debian ;;
            "fedora" | "centos" | "rhel" | "ol" | "rocky" | "alma") setup_docker_repo_fedora ;;
            "alpine") : ;;
        esac
        
        log_event "EXECUTION: Installing verified Docker packages."
        case "$OS_TYPE" in
            "alpine")
                $INSTALL_CMD docker docker-compose
                rc-update add docker boot >> ./logs/vanguard.log 2>&1
                service docker start >> ./logs/vanguard.log 2>&1
                adduser "$SUDO_USER" docker >> ./logs/vanguard.log 2>&1
            ;;
            *)
                $INSTALL_CMD docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
                systemctl enable --now docker >> ./logs/vanguard.log 2>&1
                usermod -aG docker "$SUDO_USER" >> ./logs/vanguard.log 2>&1
            ;;
        esac
    fi
}