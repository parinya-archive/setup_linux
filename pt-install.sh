#!/bin/bash
# Cisco Packet Tracer 9 Quick Installation Script
# For Ubuntu 24.04 LTS (Noble Numbat)
# Author: parinya

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Functions
print_banner() {
    echo -e "${BLUE}"
    echo "========================================"
    echo "  Cisco Packet Tracer 9 Installation"
    echo "  for Ubuntu 24.04 LTS (Noble Numbat)"
    echo "========================================"
    echo -e "${NC}"
}

print_step() {
    echo -e "${GREEN}[STEP]${NC} $1"
}

print_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

check_prerequisites() {
    print_step "Checking prerequisites..."

    # Check if running on Ubuntu
    if [ ! -f /etc/os-release ]; then
        print_error "Cannot detect operating system"
        exit 1
    fi

    . /etc/os-release
    if [ "$ID" != "ubuntu" ]; then
        print_warning "This script is designed for Ubuntu. Detected: $PRETTY_NAME"
    fi

    # Check architecture
    ARCH=$(uname -m)
    if [ "$ARCH" != "x86_64" ]; then
        print_error "Unsupported architecture: $ARCH. Required: x86_64"
        exit 1
    fi

    # Check if Ansible is installed
    if ! command -v ansible-playbook &> /dev/null; then
        print_warning "Ansible not found. Installing Ansible..."
        sudo apt-get update
        sudo apt-get install -y ansible python3-pip
    fi

    # Check RAM
    TOTAL_RAM=$(free -m | awk '/^Mem:/{print $2}')
    if [ "$TOTAL_RAM" -lt 4096 ]; then
        print_warning "Less than 4GB RAM detected. Packet Tracer may run slowly."
    fi

    # Check disk space
    DISK_SPACE=$(df -BM /opt | tail -1 | awk '{print $4}' | sed 's/[^0-9]//g')
    if [ "$DISK_SPACE" -lt 1500 ]; then
        print_error "Insufficient disk space in /opt. Required: 1.5GB, Available: ${DISK_SPACE}MB"
        exit 1
    fi

    print_info "Prerequisites check passed!"
}

check_packet_tracer_file() {
    print_step "Checking for Packet Tracer installer..."

    PT_DEB="$HOME/Downloads/CiscoPacketTracer_900_Ubuntu_64bit.deb"

    if [ ! -f "$PT_DEB" ]; then
        print_error "Packet Tracer installer not found!"
        echo ""
        echo "Please download Cisco Packet Tracer 9 from Cisco NetAcad:"
        echo "https://www.netacad.com/portal/resources/packet-tracer"
        echo ""
        echo "Then place the .deb file in your Downloads directory:"
        echo "  $PT_DEB"
        echo ""
        exit 1
    fi

    PT_SIZE=$(du -h "$PT_DEB" | cut -f1)
    print_info "Found Packet Tracer installer ($PT_SIZE)"
}

install_dependencies() {
    print_step "Installing system dependencies..."

    sudo apt-get update
    sudo apt-get install -y \
        ansible \
        git \
        curl \
        wget \
        python3-pip \
        python3-venv \
        xz-utils

    # Install ansible-creator if not present
    if ! command -v ansible-creator &> /dev/null; then
        print_info "Installing ansible-creator..."
        pip3 install --user ansible-creator
    fi
}

run_ansible_playbook() {
    print_step "Running Ansible playbook..."

    ANSIBLE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

    if [ ! -f "$ANSIBLE_DIR/playbook_packet_tracer.yml" ]; then
        print_error "Playbook not found at: $ANSIBLE_DIR/playbook_packet_tracer.yml"
        exit 1
    fi

    cd "$ANSIBLE_DIR"

    # Run the playbook
    ansible-playbook \
        -i inventory_packet_tracer.yml \
        playbook_packet_tracer.yml \
        --ask-become-pass \
        -v

    # Check exit status
    if [ $? -eq 0 ]; then
        print_info "Ansible playbook completed successfully!"
    else
        print_error "Ansible playbook failed. Check the output above for errors."
        exit 1
    fi
}

verify_installation() {
    print_step "Verifying installation..."

    if [ -f "/opt/pt/packettracer" ]; then
        print_info "Packet Tracer binary installed: /opt/pt/packettracer"
    else
        print_error "Packet Tracer binary not found!"
        return 1
    fi

    if [ -f "$HOME/.local/share/applications/packettracer.desktop" ]; then
        print_info "Desktop entry created"
    else
        print_warning "Desktop entry not found"
    fi

    if command -v packettracer &> /dev/null; then
        print_info "Command 'packettracer' is available"
    else
        print_warning "Command 'packettracer' not found in PATH"
    fi
}

print_completion() {
    echo ""
    echo -e "${GREEN}========================================"
    echo "  Installation Complete!"
    echo "========================================${NC}"
    echo ""
    echo "To launch Packet Tracer, use one of:"
    echo "  - Command line: ${YELLOW}packettracer${NC}"
    echo "  - Desktop menu: Applications → Network → Cisco Packet Tracer 9"
    echo ""
    echo "Installation locations:"
    echo "  - Binary: /opt/pt/packettracer"
    echo "  - Config: ~/.config/Packet Tracer"
    echo "  - Logs: ~/.cache/packettracer"
    echo ""
    echo "For troubleshooting, check:"
    echo "  - Log file: /var/log/packettracer-install.log"
    echo ""
}

# Main execution
main() {
    print_banner

    # Parse command line arguments
    SKIP_DEPS=false
    SKIP_VERIFY=false

    while [[ $# -gt 0 ]]; do
        case $1 in
            --skip-deps)
                SKIP_DEPS=true
                shift
                ;;
            --skip-verify)
                SKIP_VERIFY=true
                shift
                ;;
            --help)
                echo "Usage: $0 [OPTIONS]"
                echo ""
                echo "Options:"
                echo "  --skip-deps      Skip dependency installation"
                echo "  --skip-verify    Skip installation verification"
                echo "  --help           Show this help message"
                exit 0
                ;;
            *)
                print_error "Unknown option: $1"
                echo "Use --help for usage information"
                exit 1
                ;;
        esac
    done

    # Execute installation steps
    check_prerequisites
    check_packet_tracer_file

    if [ "$SKIP_DEPS" = false ]; then
        install_dependencies
    fi

    run_ansible_playbook

    if [ "$SKIP_VERIFY" = false ]; then
        verify_installation
    fi

    print_completion
}

# Run main function
main "$@"
