# Cisco Packet Tracer 9 Ansible Role

Automated installation of Cisco Packet Tracer 9 on Ubuntu 24.04 LTS (Noble Numbat) with comprehensive dependency management and compatibility fixes.

## Features

- **Ubuntu 24.04 LTS Support**: Full compatibility with Noble Numbat, including libgl1-mesa-glx workaround
- **FUSE 2/3 Compatibility**: Handles AppImage requirements for Packet Tracer 9
- **EULA Automation**: Non-interactive installation with pre-seeded EULA acceptance
- **GitHub Fallback**: Automatically pulls compatibility packages from trusted repositories
- **Desktop Integration**: Creates proper desktop entries and icons
- **Distrobox Support**: Compatible with containerized environments
- **Idempotent Operations**: Safe to run multiple times
- **Comprehensive Verification**: Post-installation validation and health checks

## Architecture Overview

```
┌─────────────────────────────────────────────────────────────┐
│                    Ansible Control Node                      │
│  ┌───────────────────────────────────────────────────────┐  │
│  │        playbook_packet_tracer.yml                      │  │
│  │  ┌─────────────────────────────────────────────────┐  │  │
│  │  │  packet_tracer Role                             │  │  │
│  │  │                                                 │  │  │
│  │  │  1. System Preparation                          │  │  │
│  │  │  2. Ubuntu 24.04 Dependency Fixes              │  │  │
│  │  │  3. Core Library Installation                   │  │  │
│  │  │  4. Graphics/OpenGL Support                     │  │  │
│  │  │  5. XCB & X11 Libraries                         │  │  │
│  │  │  6. EULA Pre-seeding                            │  │  │
│  │  │  7. Packet Tracer Installation                 │  │  │
│  │  │  8. Post-Install Configuration                  │  │  │
│  │  │  9. Desktop Integration                         │  │  │
│  │  │  10. Verification & Health Check                │  │  │
│  │  └─────────────────────────────────────────────────┘  │  │
│  └───────────────────────────────────────────────────────┘  │
└─────────────────────────────────────────────────────────────┘
                            │
                            ▼
┌─────────────────────────────────────────────────────────────┐
│                   Managed Nodes (Ubuntu)                     │
│  ┌───────────────────────────────────────────────────────┐  │
│  │  Installation Location: /opt/pt                        │  │
│  │  Config: ~/.config/Packet Tracer                      │  │
│  │  Desktop: ~/.local/share/applications/                │  │
│  │  Binary: /usr/local/bin/packettracer                  │  │
│  └───────────────────────────────────────────────────────┘  │
└─────────────────────────────────────────────────────────────┘
```

## Quick Start

### Prerequisites

- Ansible 2.14 or later
- Target system: Ubuntu 20.04 LTS or later
- Architecture: x86_64/amd64
- 4GB RAM minimum
- 1.5GB free disk space

### Step 1: Download Packet Tracer

Download Cisco Packet Tracer 9 from [Cisco NetAcad](https://www.netacad.com/portal/resources/packet-tracer) and place the `.deb` file in your `~/Downloads/` directory:

```bash
# After downloading from Cisco NetAcad
ls ~/Downloads/CiscoPacketTracer_900_Ubuntu_64bit.deb
```

### Step 2: Run the Playbook

```bash
# Using the default inventory (localhost)
ansible-playbook -i inventory_packet_tracer.yml playbook_packet_tracer.yml --ask-become-pass

# Using custom ansible.cfg
ANSIBLE_CONFIG=ansible_pt.cfg ansible-playbook playbook_packet_tracer.yml
```

### Step 3: Launch Packet Tracer

```bash
# From command line
packettracer

# Or from desktop application menu
# Applications → Network → Cisco Packet Tracer 9
```

## Directory Structure

```
config_linux/
├── ansible_pt.cfg                 # Ansible configuration
├── playbook_packet_tracer.yml     # Main playbook
├── inventory_packet_tracer.yml    # Inventory file
├── group_vars/
│   └── packettracer_servers.yml   # Group variables
├── roles/
│   └── packet_tracer/
│       ├── defaults/
│       │   └── main.yml           # Default variables
│       ├── vars/
│       │   └── main.yml           # OS-specific variables
│       ├── tasks/
│       │   └── main.yml           # Installation tasks
│       ├── handlers/
│       │   └── main.yml           # Event handlers
│       ├── templates/
│       │   └── *.j2               # Template files
│       ├── files/
│       │   └── (static files)     # Static files
│       └── meta/
│           ├── main.yml           # Role metadata
│           └── argument_specs.yml # Argument validation
├── galaxy.yml                      # Collection metadata
└── README_PACKET_TRACER.md        # This file
```

## Role Variables

### Core Variables

| Variable | Default | Description |
|----------|---------|-------------|
| `pt_version` | `9.0.0` | Packet Tracer version |
| `pt_deb_filename` | `CiscoPacketTracer_900_Ubuntu_64bit.deb` | Debian package filename |
| `pt_local_path` | `~/Downloads/{{ pt_deb_filename }}` | Local path to .deb file |
| `pt_install_dir` | `/opt/pt` | Installation directory |

### Ubuntu 24.04 Compatibility

| Variable | Default | Description |
|----------|---------|-------------|
| `pt_noble_compat_mode` | `true` | Enable Ubuntu 24.04 compatibility |
| `pt_install_libgl_mesa_glx` | `true` | Install legacy OpenGL libraries |
| `pt_use_github_fallback` | `true` | Use GitHub dependency packages |

### Installation Options

| Variable | Default | Description |
|----------|---------|-------------|
| `pt_auto_accept_eula` | `true` | Auto-accept EULA |
| `pt_create_desktop_entry` | `true` | Create desktop launcher |
| `pt_configure_fuse` | `true` | Configure FUSE for AppImage |
| `pt_cleanup_temp_files` | `true` | Clean up temp files after install |

### Security & Verification

| Variable | Default | Description |
|----------|---------|-------------|
| `pt_verify_checksum` | `false` | Verify package checksum |
| `pt_expected_checksum` | `""` | Expected SHA256 checksum |

## Usage Examples

### Basic Installation

```yaml
- hosts: localhost
  roles:
    - role: packet_tracer
```

### Custom Configuration

```yaml
- hosts: packettracer_servers
  roles:
    - role: packet_tracer
      vars:
        pt_version: "9.0.0"
        pt_noble_compat_mode: true
        pt_auto_accept_eula: true
        pt_create_desktop_entry: true
```

### Production Deployment

```yaml
- hosts: computer_lab
  become: true
  roles:
    - role: packet_tracer
      vars:
        pt_verify_checksum: true
        pt_expected_checksum: "abc123..."
        pt_log_level: "debug"
```

## Tags

Use tags for selective execution:

```bash
# Install only (skip verification)
ansible-playbook playbook.yml --tags "pt,pt-install"

# Dependencies only
ansible-playbook playbook.yml --tags "pt-deps"

# Ubuntu 24.04 fixes only
ansible-playbook playbook.yml --tags "pt-noble"

# Desktop integration only
ansible-playbook playbook.yml --tags "pt-desktop"

# Full verification only
ansible-playbook playbook.yml --tags "pt-verify"
```

Available tags:
- `pt` - All Packet Tracer tasks
- `pt-deps` - Dependencies installation
- `pt-noble` - Ubuntu 24.04 specific fixes
- `pt-install` - Main installation
- `pt-config` - Configuration tasks
- `pt-desktop` - Desktop integration
- `pt-fuse` - FUSE configuration
- `pt-verify` - Verification tasks

## Ubuntu 24.04 LTS Compatibility

This role handles the following Ubuntu 24.04 (Noble Numbat) specific issues:

### 1. Missing libgl1-mesa-glx

**Problem**: Package removed from Ubuntu 24.04 repositories

**Solution**: Installs from Ubuntu 22.04 compatible package via GitHub fallback

```yaml
pt_install_libgl_mesa_glx: true
pt_github_repo: "https://github.com/farhatizakaria/packet-tracer-ubuntu-deps.git"
```

### 2. FUSE 2/3 Transition

**Problem**: Packet Tracer AppImage requires FUSE 2, Ubuntu 24.04 uses FUSE 3

**Solution**: Installs `libfuse2t64` compatibility package

```yaml
pt_install_libfuse2: true
```

### 3. XCB Library Updates

**Problem**: Missing XCB extensions causing segmentation faults

**Solution**: Installs comprehensive XCB library suite

```yaml
pt_xcb_deps:
  - libxcb-xinerama0
  - libxcb-cursor0
  - libxcb-icccm4
  # ... more
```

## Troubleshooting

### Installation Fails

1. **Check system requirements**:
   ```bash
   ansible-playbook playbook.yml --tags "pt,pt-verify" -vv
   ```

2. **Verify .deb file exists**:
   ```bash
   ls -lh ~/Downloads/CiscoPacketTracer_*.deb
   ```

3. **Check log file**:
   ```bash
   cat /var/log/packettracer-install.log
   ```

### Packet Tracer Won't Launch

1. **Verify installation**:
   ```bash
   ls -la /opt/pt/packettracer
   ```

2. **Check OpenGL libraries**:
   ```bash
   ldconfig -p | grep mesa
   ```

3. **Test launch manually**:
   ```bash
   /opt/pt/packettracer --no-sandbox
   ```

### Permission Issues

```bash
# Fix ownership
sudo chown -R $USER:$USER ~/.config/Packet\ Tracer
sudo chown -R $USER:$USER ~/.cache/packettracer
```

## Development

### Testing in Check Mode

```bash
ansible-playbook playbook.yml --check
```

### Debug Mode

```bash
ansible-playbook playbook.yml -vvv
```

### Custom Inventory

```bash
ansible-playbook -i custom_inventory.yml playbook.yml
```

## Contributing

Contributions are welcome! Please ensure:

1. Code follows Ansible best practices
2. Variables are properly documented
3. Tasks are idempotent
4. Error handling is comprehensive

## License

MIT License - see LICENSE file for details

## References

- [Cisco Packet Tracer](https://www.netacad.com/portal/resources/packet-tracer)
- [Ubuntu 24.04 LTS Release Notes](https://discourse.ubuntu.com/t/ubuntu-24-04-lts-noble-numbat-release-notes/39890)
- [Ansible Documentation](https://docs.ansible.com/)
- [farhatizakaria/packet-tracer-ubuntu-deps](https://github.com/farhatizakaria/packet-tracer-ubuntu-deps)

## Author

Created by parinya for Cisco Packet Tracer deployment on Ubuntu 24.04 LTS

---

**Last Updated**: 2026-02-22
**Ansible Version**: 2.14+
**Target OS**: Ubuntu 20.04 LTS, 22.04 LTS, 24.04 LTS
