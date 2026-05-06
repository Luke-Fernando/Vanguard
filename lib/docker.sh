#!/bin/bash


docker_debian() {
    echo "Removing conflicting Docker packages on $OS_TYPE..."
    log_event "CLEANUP: Removing conflicting Docker packages on $OS_TYPE."
    $REMOVE_CMD docker.io \
    docker-compose \
    docker-compose-v2 \
    docker-doc \
    podman-docker \
    containerd runc >> ./logs/vanguard.log 2>&1 || true
    
    echo "Updating system repositories..."
    $UPDATE_CMD 2>&1 | tee -a ./logs/vanguard.log
    
    echo "Installing Docker for Debian..."
    log_event "EXECUTION: Installing verified Docker packages."
    echo "Updating system repositories..."
    log_event "CLEANUP: Updating system repositories."
    $UPDATE_CMD 2>&1 | tee -a ./logs/vanguard.log
    
    echo "Installing Docker for RHEL..."
    {
        $PKG_MANAGER install ca-certificates curl
        install -m 0755 -d /etc/apt/keyrings
        curl -fsSL https://download.docker.com/linux/debian/gpg -o /etc/apt/keyrings/docker.asc
        chmod a+r /etc/apt/keyrings/docker.asc
        
        tee /etc/apt/sources.list.d/docker.sources <<EOF
Types: deb
URIs: https://download.docker.com/linux/debian
Suites: $(. /etc/os-release && echo "$VERSION_CODENAME")
Components: stable
Architectures: $(dpkg --print-architecture)
Signed-By: /etc/apt/keyrings/docker.asc
EOF
    } 2>&1 | tee -a ./logs/vanguard.log
    $UPDATE_CMD 2>&1 | tee -a ./logs/vanguard.log
}

docker_RHEL() {
    echo "Removing conflicting Docker packages on $OS_TYPE..."
    log_event "CLEANUP: Removing conflicting Docker packages on $OS_TYPE."
    $REMOVE_CMD docker \
    docker-client \
    docker-client-latest \
    docker-common \
    docker-latest \
    docker-latest-logrotate \
    docker-logrotate \
    docker-engine \
    podman \
    runc >> ./logs/vanguard.log 2>&1 || true
    
    echo "Updating system repositories..."
    log_event "CLEANUP: Updating system repositories."
    $UPDATE_CMD 2>&1 | tee -a ./logs/vanguard.log
    
    echo "Installing Docker for RHEL..."
    
    {
        $INSTALL_CMD dnf-plugins-core
        $PKG_MANAGER config-manager --add-repo https://download.docker.com/linux/rhel/docker-ce.repo
        $PKG_MANAGER install docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
    } 2>&1 | tee -a ./logs/vanguard.log
}

docker_fedora() {
    echo "Removing conflicting Docker packages on $OS_TYPE..."
    log_event "CLEANUP: Removing conflicting Docker packages on $OS_TYPE."
    $REMOVE_CMD docker \
    docker-client \
    docker-client-latest \
    docker-common \
    docker-latest \
    docker-latest-logrotate \
    docker-logrotate \
    docker-selinux \
    docker-engine-selinux \
    docker-engine >> ./logs/vanguard.log 2>&1 || true
    
    echo "Updating system repositories..."
    $UPDATE_CMD 2>&1 | tee -a ./logs/vanguard.log
    
    echo "Installing Docker for Fedora..."
    {
        $PKG_MANAGER config-manager addrepo --from-repofile https://download.docker.com/linux/fedora/docker-ce.repo
        $PKG_MANAGER install docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
    } 2>&1 | tee -a ./logs/vanguard.log
}

docker_alpine() {
    {
        $INSTALL_CMD docker docker-compose
    } 2>&1 | tee -a ./logs/vanguard.log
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
        
        case "$OS_TYPE" in
            "ubuntu" | "debian")
                docker_debian
                {
                    systemctl start docker
                    usermod -aG docker "$SUDO_USER"
                } 2>&1 | tee -a ./logs/vanguard.log
            ;;
            "centos" | "rhel" | "ol" | "rocky" | "alma")
                docker_RHEL
                {
                    systemctl enable --now docker
                    usermod -aG docker "$SUDO_USER"
                } 2>&1 | tee -a ./logs/vanguard.log
            ;;
            "fedora")
                docker_fedora
                {
                    systemctl enable --now docker
                    usermod -aG docker "$SUDO_USER"
                } 2>&1 | tee -a ./logs/vanguard.log
            ;;
            "alpine")
                docker_alpine
                {
                    rc-update add docker boot
                    service docker start
                    adduser "$SUDO_USER" docker
                } 2>&1 | tee -a ./logs/vanguard.log
            ;;
        esac
    fi
}