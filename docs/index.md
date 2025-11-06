# MGK Fleet Documentation Index

## Project Overview

**Type:** Infrastructure as Code with single monolith repository  
**Architecture:** **Implemented** Impermanent Infrastructure using NixOS + ZFS  
**Primary Language:** Nix (DSL for system configuration)  
**Operating System:** NixOS 25.05 (unstable)  
**Note:** Ephemeral root filesystem implemented; ephemeral home directories planned

### Quick Reference

- **Tech Stack:** NixOS, Nix Flakes, Disko, nixos-anywhere, sops-nix, ZFS, Home Manager, Attic, Nushell, VirtualBox
- **Architecture Pattern:** Impermanent Infrastructure with ephemeral root filesystem
- **Entry Point:** `flake.nix` - defines all NixOS system configurations
- **Deployment:** `./bin/day0-deploy <hostname> <ip-address>`

## Generated Documentation

### Core Infrastructure Documentation

- **[Project Overview](./project-overview.md)**  
  Executive summary, goals, technical classification, and innovation highlights

- **[Architecture](./architecture.md)** _(189 lines)_  
  Complete technical architecture documentation including impermanent infrastructure pattern, ZFS design, and system integration

- **[Source Tree Analysis](./source-tree-analysis.md)** _(142 lines)_  
  Comprehensive directory structure with annotations, critical folders, and integration points

- **[Development Guide](./development-guide.md)** _(233 lines)_  
  Complete setup, workflow, testing, and troubleshooting instructions

### Existing Documentation

- **[Main README](../README.md)** _(423 lines)_  
  Comprehensive project documentation including technology stack, ZFS layout, impermanence mechanism, and usage instructions

- **[BMAD Method Documentation](../bmad/)**  
  Extensive workflow and agent documentation for the BMAD development framework

## Getting Started

### Prerequisites
1. **Install Nix**: `sh <(curl -L https://nixos.org/nix/install) --daemon`
2. **Enable Flakes**: Add `experimental-features = nix-command flakes` to `~/.config/nix/nix.conf`
3. **Enter Development Environment**: `nix develop`

### Quick Start Workflow
```bash
# Test configuration locally
./bin/test-build <hostname>

# Explore evaluated configuration
./bin/explore-config <hostname>

# Format and lint code
alejandra . && statix check

# Deploy new machine (destructive)
./bin/day0-deploy <hostname> <ip-address>
```

### Development Commands
| Command | Purpose | Example |
|---------|---------|---------|
| `./bin/test-build` | Test configuration locally | `./bin/test-build nixos-01` |
| `./bin/explore-config` | Inspect configuration | `./bin/explore-config orthanc networking.hostname` |
| `./bin/list-hosts` | List available hosts | `./bin/list-hosts` |
| `./bin/gen-machine-id` | Generate unique machine ID | `./bin/gen-machine-id new-server` |
| `./bin/vm-nixos-01.sh` | VM management | `./bin/vm-nixos-01.sh --create` |

## Fleet Architecture

### Host Structure
- **nixos-01**: Development/testing machine
- **nix-cache**: Binary cache server (Attic infrastructure)
- **orthanc**: Production services

### Configuration Philosophy
- **Declarative**: All configuration as Nix code
- **Modular**: Roles and profiles pattern
- **Impermanent**: Ephemeral root with persistent state separation
- **Automated**: Single-command deployments

### Technology Highlights

#### Impermanent Infrastructure
- **Golden Image**: `system/root` ZFS dataset
- **Live System**: `system/live` ZFS clone (fresh on every boot)
- **Persistence**: `/persist/` directory contains all persistent data
- **Atomic Rollback**: ZFS snapshots enable instant recovery

#### Security & Secrets
- **sops-nix**: Encrypted secrets in Git repository
- **Two-tier Key**: Master GPG + repository-specific age keys
- **Workflow**: `sops <filename>` for secure editing

#### Development Environment
- **Unified Tooling**: All tools available via `nix develop`
- **Quality Assurance**: Automated formatting (alejandra), linting (statix), dead code detection (deadnix)
- **Testing**: VM-based integration testing with VirtualBox

## Key Concepts

### Roles & Profiles Pattern
```
Host Configuration
├── Role (Machine Identity)
└── Profiles (Single-Purpose Building Blocks)
    ├── Service Profiles (individual services)
    └── Feature Profiles (cross-cutting capabilities)
```

### ZFS Layout
```
<hostname>/
├── local/nix           # Nix store (critical)
├── safe/               # System state (persisted)
│   ├── etc/           # System configuration
│   ├── persist/       # Central persistence reference
│   └── var/           # Service state
├── system/             # Operating system (impermanent)
│   ├── root           # Golden image
│   └── live           # Active boot filesystem
└── user/              # User data hierarchy
    └── home/          # User directories
```

### Package Management
- **System Packages**: Added to NixOS profiles in `modules/nixos/profiles/`
- **User Packages**: Added to Home Manager in `modules/home-manager/`
- **Development Tools**: Available in `nix develop` shell
- **Temporary Tools**: Use `nix shell nixpkgs#<package>`

## Operational Reference

### Adding New Host
1. Copy template: `cp -r hosts/nixos-01 hosts/new-server`
2. Generate ID: `./bin/gen-machine-id new-server`
3. Configure: Edit `disk.nix` and `default.nix`
4. Test: `./bin/test-build new-server`
5. Deploy: `./bin/day0-deploy new-server <ip-address>`

### Configuration Development
1. Modify Nix files in `modules/` or `hosts/`
2. Test locally: `./bin/test-build <hostname>`
3. Format: `alejandra .`
4. Lint: `statix check && deadnix --recursive`
5. Deploy: Use Day 0 or planned Day N workflow

### Secrets Management
- **Edit Secrets**: `sops hosts/<hostname>/secrets/secret-file`
- **Add New Secrets**: Ensure files match `.sops.yaml` patterns
- **Key Access**: Requires GPG key for decryption

### VM Testing
- **Create**: `./bin/vm-nixos-01.sh --create`
- **Destroy**: `./bin/vm-nixos-01.sh --destroy`
- **Purpose**: Safe integration testing environment

## Integration Points

### External Dependencies
- **Nix Community**: disko, home-manager, nixos-anywhere, sops-nix, attic
- **NixOS**: Base system and package repository
- **VirtualBox**: Development and testing platform
- **ZFS**: Advanced filesystem with snapshot and clone capabilities

### Internal Architecture
- **Host Communication**: SSH and service networking
- **Shared Services**: Attic cache serving all fleet hosts
- **Configuration Inheritance**: Common base + role-specific layers
- **Unified Secrets**: sops-nix across entire fleet

## Advanced Topics

### Binary Cache (Attic)
- **Server**: Running on `nix-cache` host
- **Client**: Automatic in all fleet NixOS configurations
- **Benefits**: Eliminates package re-downloads across fleet
- **Management**: `./bin/attic-push`, `./bin/attic-fetch-client-keys`

### Health Checking (Planned)
- **ZFS Validation**: Dataset layout verification
- **Service Monitoring**: systemd service health checks
- **Network Validation**: Connectivity and configuration verification
- **Integration Testing**: Automated VM-based validation

### Impermanence Benefits
- **Security**: Clean state prevents malware persistence
- **Reliability**: Automatic recovery from configuration errors
- **Simplicity**: No manual cleanup or drift management
- **Consistency**: Identical system state on every boot

---

## Documentation Navigation

1. **Start Here**: [Project Overview](./project-overview.md) for high-level understanding
2. **Technical Deep Dive**: [Architecture](./architecture.md) for system design
3. **Development**: [Development Guide](./development-guide.md) for setup and workflow
4. **Structure**: [Source Tree Analysis](./source-tree-analysis.md) for directory layout
5. **Original Source**: [Main README](../README.md) for comprehensive project details

---

*Generated: 2025-10-31T20:45:07.149Z*  
*Source: Exhaustive analysis of MGK Fleet infrastructure project*  
*AI Retrieval: Primary entry point for comprehensive project documentation*