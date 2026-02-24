#!/usr/bin/env bash

################################################################################
# Docker Installation Script for Ubuntu 24.04
# 
# Description: Automated script to install the latest Docker Engine and 
#              Docker Compose plugin from official Docker repositories
# Version: 1.0.0
# Author: vibhatsrivastava
# Date: February 24, 2026
# License: MIT
#
# Usage: sudo ./install_docker.sh
################################################################################

set -euo pipefail

# Color codes for output
readonly RED='\033[0;31m'
readonly GREEN='\033[0;32m'
readonly YELLOW='\033[1;33m'
readonly BLUE='\033[0;34m'
readonly NC='\033[0m' # No Color

# Script configuration
readonly DOCKER_GPG_KEY_URL="https://download.docker.com/linux/ubuntu/gpg"
readonly DOCKER_GPG_KEY_PATH="/etc/apt/keyrings/docker.asc"
readonly DOCKER_REPO_FILE="/etc/apt/sources.list.d/docker.sources"
readonly DOCKER_REPO_URL="https://download.docker.com/linux/ubuntu"

################################################################################
# Helper Functions
################################################################################

# Print colored output
print_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1" >&2
}

# Print section header
print_header() {
    echo ""
    echo -e "${GREEN}========================================${NC}"
    echo -e "${GREEN}$1${NC}"
    echo -e "${GREEN}========================================${NC}"
}

# Error handler
error_exit() {
    print_error "$1"
    print_error "Installation failed. Please check the error message above."
    exit 1
}

# Trap errors
trap 'error_exit "An error occurred on line $LINENO. Installation aborted."' ERR

################################################################################
# System Checks
################################################################################

check_system_compatibility() {
    print_header "Checking System Compatibility"
    
    # Check if running on Ubuntu
    if [ ! -f /etc/os-release ]; then
        error_exit "Cannot detect OS. This script is designed for Ubuntu 24.04."
    fi
    
    source /etc/os-release
    
    if [ "$ID" != "ubuntu" ]; then
        error_exit "This script is designed for Ubuntu. Detected: $ID"
    fi
    
    print_info "Operating System: $PRETTY_NAME"
    
    # Check Ubuntu version
    if [ "$VERSION_ID" != "24.04" ]; then
        print_warning "This script is optimized for Ubuntu 24.04. Detected: $VERSION_ID"
        print_warning "Continuing anyway, but compatibility is not guaranteed."
    else
        print_success "Ubuntu 24.04 detected"
    fi
    
    # Check architecture
    ARCH=$(dpkg --print-architecture)
    print_info "Architecture: $ARCH"
    
    case "$ARCH" in
        amd64|arm64|armhf)
            print_success "Architecture is supported"
            ;;
        *)
            error_exit "Unsupported architecture: $ARCH. Supported: amd64, arm64, armhf"
            ;;
    esac
    
    # Check if running as root or with sudo
    if [ "$EUID" -ne 0 ]; then
        error_exit "This script must be run with sudo or as root"
    fi
    
    # Detect actual user (not root when using sudo)
    if [ -n "${SUDO_USER:-}" ]; then
        ACTUAL_USER="$SUDO_USER"
    else
        ACTUAL_USER="$(whoami)"
    fi
    
    print_info "Installing Docker for user: $ACTUAL_USER"
    print_success "System compatibility check passed"
}

################################################################################
# Remove Conflicting Packages
################################################################################

remove_old_packages() {
    print_header "Removing Conflicting Packages"
    
    local packages_to_remove=(
        "docker.io"
        "docker-compose"
        "docker-compose-v2"
        "docker-doc"
        "podman-docker"
        "containerd"
        "runc"
    )
    
    print_info "Checking for conflicting packages..."
    
    # Set non-interactive mode
    export DEBIAN_FRONTEND=noninteractive
    
    for package in "${packages_to_remove[@]}"; do
        if dpkg -l | grep -q "^ii  $package "; then
            print_info "Removing $package..."
            apt-get remove -y "$package" >/dev/null 2>&1 || true
        fi
    done
    
    # Clean up
    apt-get autoremove -y >/dev/null 2>&1 || true
    
    print_success "Conflicting packages removed"
}

################################################################################
# Install Prerequisites
################################################################################

install_prerequisites() {
    print_header "Installing Prerequisites"
    
    print_info "Updating package index..."
    apt-get update -qq || error_exit "Failed to update package index"
    
    print_info "Installing prerequisite packages..."
    apt-get install -y ca-certificates curl gnupg >/dev/null 2>&1 || \
        error_exit "Failed to install prerequisites"
    
    print_success "Prerequisites installed"
}

################################################################################
# Setup Docker Repository
################################################################################

setup_docker_repository() {
    print_header "Setting Up Docker Official Repository"
    
    # Create keyrings directory
    print_info "Creating keyrings directory..."
    install -m 0755 -d /etc/apt/keyrings || \
        error_exit "Failed to create keyrings directory"
    
    # Download Docker GPG key
    print_info "Downloading Docker GPG key..."
    curl -fsSL "$DOCKER_GPG_KEY_URL" -o "$DOCKER_GPG_KEY_PATH" || \
        error_exit "Failed to download Docker GPG key"
    
    chmod a+r "$DOCKER_GPG_KEY_PATH" || \
        error_exit "Failed to set GPG key permissions"
    
    print_success "Docker GPG key installed"
    
    # Get Ubuntu codename
    source /etc/os-release
    UBUNTU_CODENAME="${UBUNTU_CODENAME:-$VERSION_CODENAME}"
    
    # Create Docker repository configuration (DEB822 format)
    print_info "Adding Docker repository..."
    cat > "$DOCKER_REPO_FILE" <<EOF
Types: deb
URIs: $DOCKER_REPO_URL
Suites: $UBUNTU_CODENAME
Components: stable
Architectures: $ARCH
Signed-By: $DOCKER_GPG_KEY_PATH
EOF
    
    if [ ! -f "$DOCKER_REPO_FILE" ]; then
        error_exit "Failed to create Docker repository configuration"
    fi
    
    print_success "Docker repository configuration created"
    
    # Update package index with new repository
    print_info "Updating package index with Docker repository..."
    apt-get update -qq || error_exit "Failed to update package index"
    
    print_success "Docker repository added successfully"
}

################################################################################
# Install Docker Packages
################################################################################

install_docker_packages() {
    print_header "Installing Docker Packages"
    
    local docker_packages=(
        "docker-ce"
        "docker-ce-cli"
        "containerd.io"
        "docker-buildx-plugin"
        "docker-compose-plugin"
    )
    
    print_info "Installing Docker Engine, CLI, and plugins..."
    print_info "This may take a few minutes..."
    
    export DEBIAN_FRONTEND=noninteractive
    apt-get install -y "${docker_packages[@]}" || \
        error_exit "Failed to install Docker packages"
    
    print_success "Docker packages installed successfully"
}

################################################################################
# Verify Docker Service
################################################################################

verify_docker_service() {
    print_header "Verifying Docker Service"
    
    # Check if Docker service is active
    if systemctl is-active --quiet docker; then
        print_success "Docker service is running"
    else
        print_warning "Docker service is not running. Starting it now..."
        systemctl start docker || error_exit "Failed to start Docker service"
        
        # Verify it started
        if systemctl is-active --quiet docker; then
            print_success "Docker service started successfully"
        else
            error_exit "Failed to start Docker service"
        fi
    fi
}

################################################################################
# Configure Docker Group
################################################################################

configure_docker_group() {
    print_header "Configuring Docker Group"
    
    # Create docker group if it doesn't exist
    if ! getent group docker >/dev/null; then
        print_info "Creating docker group..."
        groupadd docker || error_exit "Failed to create docker group"
    fi
    
    # Add user to docker group
    print_info "Adding user '$ACTUAL_USER' to docker group..."
    usermod -aG docker "$ACTUAL_USER" || \
        error_exit "Failed to add user to docker group"
    
    print_success "User '$ACTUAL_USER' added to docker group"
    print_warning "You need to log out and log back in for group changes to take effect"
    print_warning "Alternatively, run: newgrp docker"
}

################################################################################
# Enable Docker Autostart
################################################################################

enable_docker_autostart() {
    print_header "Enabling Docker Autostart"
    
    print_info "Enabling Docker service to start on boot..."
    systemctl enable docker.service >/dev/null 2>&1 || \
        error_exit "Failed to enable docker.service"
    
    print_info "Enabling containerd service to start on boot..."
    systemctl enable containerd.service >/dev/null 2>&1 || \
        error_exit "Failed to enable containerd.service"
    
    print_success "Docker autostart enabled"
}

################################################################################
# Run Verification Tests
################################################################################

run_verification_tests() {
    print_header "Running Verification Tests"
    
    # Test Docker version
    print_info "Docker Engine version:"
    docker --version || error_exit "Failed to get Docker version"
    
    # Test Docker Compose version
    print_info "Docker Compose version:"
    docker compose version || error_exit "Failed to get Docker Compose version"
    
    # Run hello-world container
    print_info "Running hello-world container test..."
    if docker run --rm hello-world >/dev/null 2>&1; then
        print_success "Docker Engine test passed (hello-world container ran successfully)"
    else
        error_exit "Docker Engine test failed"
    fi
    
    # Show Docker service status
    print_info "Docker service status:"
    systemctl status docker --no-pager --lines=0 || true
    
    print_success "All verification tests passed"
}

################################################################################
# Main Installation Flow
################################################################################

main() {
    echo ""
    echo -e "${GREEN}╔════════════════════════════════════════════════╗${NC}"
    echo -e "${GREEN}║  Docker Installation Script for Ubuntu 24.04  ║${NC}"
    echo -e "${GREEN}║              Version 1.0.0                     ║${NC}"
    echo -e "${GREEN}╚════════════════════════════════════════════════╝${NC}"
    echo ""
    
    check_system_compatibility
    remove_old_packages
    install_prerequisites
    setup_docker_repository
    install_docker_packages
    verify_docker_service
    configure_docker_group
    enable_docker_autostart
    run_verification_tests
    
    # Installation complete
    print_header "Installation Complete!"
    echo ""
    print_success "Docker Engine and Docker Compose plugin have been installed successfully!"
    echo ""
    print_info "Installed components:"
    echo "  • Docker Engine (docker-ce)"
    echo "  • Docker CLI (docker-ce-cli)"
    echo "  • containerd.io"
    echo "  • Docker Buildx plugin"
    echo "  • Docker Compose plugin"
    echo ""
    print_info "Next steps:"
    echo "  1. Log out and log back in (or run: newgrp docker)"
    echo "  2. Verify installation: docker --version"
    echo "  3. Test Docker: docker run hello-world"
    echo "  4. Test Compose: docker compose version"
    echo ""
    print_warning "IMPORTANT: You must log out and log back in for group changes to take effect!"
    echo ""
}

# Execute main function
main "$@"
