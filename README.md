# Docker Installation Script for Ubuntu 24.04

Automated bash script to install the latest version of Docker Engine and Docker Compose plugin on Ubuntu 24.04 (Noble Numbat) from official Docker repositories.

## Features

- ✅ Installs latest Docker Engine from official Docker repositories
- ✅ Installs Docker Compose as a plugin (modern `docker compose` syntax)
- ✅ Removes conflicting old Docker packages automatically
- ✅ Configures Docker to start on system boot
- ✅ Adds current user to docker group for non-root access
- ✅ Runs verification tests to ensure proper installation
- ✅ Comprehensive error handling and colored output
- ✅ Non-interactive mode suitable for automation

## What Gets Installed

The script installs the following official Docker components:

- **Docker Engine** (`docker-ce`) - Core Docker runtime
- **Docker CLI** (`docker-ce-cli`) - Command-line interface
- **containerd.io** - Container runtime with runc
- **Docker Buildx Plugin** - Extended build capabilities
- **Docker Compose Plugin** - Multi-container application management

## Prerequisites

- **Operating System**: Ubuntu 24.04 LTS (Noble Numbat)
- **Architecture**: x86_64/amd64, ARM64, or ARMhf
- **Privileges**: sudo or root access
- **Network**: Internet connection to download packages

## Installation

### Quick Start

```bash
# Download the script
curl -fsSL https://raw.githubusercontent.com/vibhatsrivastava/Install_Docker/main/install_docker.sh -o install_docker.sh

# Make it executable
chmod +x install_docker.sh

# Run with sudo
sudo ./install_docker.sh
```

### Manual Installation

```bash
# Clone the repository
git clone https://github.com/vibhatsrivastava/Install_Docker.git
cd Install_Docker

# Make the script executable
chmod +x install_docker.sh

# Run the script with sudo
sudo ./install_docker.sh
```

## Usage

Simply run the script with sudo privileges:

```bash
sudo ./install_docker.sh
```

The script will:
1. Check system compatibility (Ubuntu 24.04, architecture, permissions)
2. Remove conflicting old Docker packages
3. Install prerequisites (ca-certificates, curl, gnupg)
4. Set up Docker's official GPG key and repository
5. Install Docker Engine, CLI, and plugins
6. Verify Docker service is running
7. Add your user to the docker group
8. Enable Docker to start automatically on boot
9. Run verification tests (hello-world container)

## Post-Installation

### Activate Docker Group Membership

After installation, you need to log out and log back in for group changes to take effect.

**Option 1 - Log out and log back in** (Recommended)
```bash
# Log out of your session and log back in
```

**Option 2 - Use newgrp** (Temporary for current session)
```bash
newgrp docker
```

### Verify Installation

After logging back in, verify Docker is working without sudo:

```bash
# Check Docker version
docker --version

# Check Docker Compose version
docker compose version

# Run test container
docker run hello-world

# Check Docker service status
systemctl status docker
```

Expected output:
- Docker version 20.10+ or higher
- Docker Compose version 2.x (plugin)
- Hello-world container runs successfully
- Docker service is active and running

## Docker Compose Usage

This script installs Docker Compose as a **plugin** (v2), not the standalone version.

**Correct syntax** (with space):
```bash
docker compose up
docker compose down
docker compose version
```

**Old syntax** ❌ (not supported):
```bash
docker-compose up    # This will NOT work
```

## Script Output

The script provides color-coded output:
- 🔵 **Blue (INFO)**: Informational messages
- 🟢 **Green (SUCCESS)**: Successful operations
- 🟡 **Yellow (WARNING)**: Warnings that don't stop installation
- 🔴 **Red (ERROR)**: Critical errors that stop installation

## Troubleshooting

### Permission Denied Error

**Problem**: `Got permission denied while trying to connect to the Docker daemon socket`

**Solution**:
```bash
# Ensure you're in the docker group
groups

# If 'docker' is not listed, add yourself
sudo usermod -aG docker $USER

# Log out and log back in, then verify
groups
```

### Docker Service Not Running

**Problem**: Docker commands fail because service is not running

**Solution**:
```bash
# Check service status
sudo systemctl status docker

# Start Docker service
sudo systemctl start docker

# Enable autostart
sudo systemctl enable docker
```

### Old Docker Configuration Issues

If you previously installed Docker and have permission issues with `~/.docker/config.json`:

```bash
# Fix ownership
sudo chown "$USER":"$USER" "$HOME/.docker" -R
sudo chmod g+rwx "$HOME/.docker" -R
```

### Conflicting Packages

If installation fails due to package conflicts:

```bash
# Manually remove all Docker-related packages
sudo apt-get remove docker docker-engine docker.io containerd runc docker-compose

# Remove Docker data (WARNING: This deletes all containers, images, and volumes)
sudo rm -rf /var/lib/docker
sudo rm -rf /var/lib/containerd

# Run the installation script again
sudo ./install_docker.sh
```

### Network/Download Issues

If downloads fail:
- Check your internet connection
- Verify you can reach https://download.docker.com
- Check if a firewall is blocking the connection
- Try running the script again (it's safe to re-run)

## Uninstalling Docker

To completely remove Docker from your system:

```bash
# Stop Docker service
sudo systemctl stop docker
sudo systemctl stop containerd

# Remove Docker packages
sudo apt-get purge docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin

# Remove Docker data (WARNING: This deletes all containers, images, and volumes)
sudo rm -rf /var/lib/docker
sudo rm -rf /var/lib/containerd

# Remove Docker group
sudo groupdel docker

# Remove repository configuration
sudo rm /etc/apt/sources.list.d/docker.sources
sudo rm /etc/apt/keyrings/docker.asc

# Clean up
sudo apt-get autoremove
sudo apt-get autoclean
```

## System Requirements

- **OS**: Ubuntu 24.04 LTS (may work on other versions with warnings)
- **RAM**: Minimum 2GB (4GB+ recommended)
- **Disk**: At least 10GB free space
- **CPU**: 64-bit processor
- **Network**: Active internet connection

## Security Considerations

⚠️ **Important**: Users in the `docker` group have root-level privileges on the system. Only add trusted users to the docker group.

See [Docker security documentation](https://docs.docker.com/engine/security/) for more information.

## Repository Structure

```
Install_Docker/
├── install_docker.sh    # Main installation script
├── README.md           # This file
└── LICENSE            # MIT License
```

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## Author

**Vibhat Srivastava** - [@vibhatsrivastava](https://github.com/vibhatsrivastava)

## Acknowledgments

- [Official Docker Documentation](https://docs.docker.com/engine/install/ubuntu/)
- Docker Community

## Support

If you encounter any issues or have questions:
- Check the [Troubleshooting](#troubleshooting) section
- Open an issue on [GitHub](https://github.com/vibhatsrivastava/Install_Docker/issues)
- Consult the [Official Docker Documentation](https://docs.docker.com/)

---

**Note**: This script follows Docker's official installation guidelines for Ubuntu and uses the modern DEB822 repository format and Docker Compose plugin architecture (v2).
