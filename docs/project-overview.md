# Project Overview - MGK Fleet

## Executive Summary

**MGK Fleet** is a sophisticated **declarative infrastructure as code** solution that implements a **cutting-edge impermanent infrastructure pattern** using NixOS, Nix Flakes, and ZFS. This system enables atomic rollbacks, reproducible deployments, and centralized fleet management across multiple hosts, representing a next-generation approach to infrastructure automation.

**Key Innovation**: **Implemented** ephemeral root filesystem with persistent state separation, allowing systems to reset to a pristine state on every boot while maintaining all critical data and configuration declaratively. **Note**: Home directories remain persistent (ephemeral home directories are planned for future enhancement).

## Project Purpose & Goals

### Primary Objectives
- **Declarative Management**: Every aspect of machine configuration defined as code
- **Automated Installation**: Robust, repeatable system for installing NixOS on new machines
- **Centralized Fleet Management**: Push updates to entire fleet from single repository
- **Reproducibility**: Combine NixOS generations and ZFS snapshots for atomic rollbacks
- **Impermanence**: Configure systems with ephemeral root, persistent data mounted separately

### Core Problems Solved
1. **Configuration Drift**: Eliminate manual configuration changes with declarative infrastructure
2. **Deployment Complexity**: Automate initial installation and ongoing updates
3. **State Management**: Handle persistent state vs. ephemeral system components
4. **Recovery & Rollback**: Enable atomic system recovery from bad deployments
5. **Secrets Management**: Securely store and deploy encrypted secrets
6. **Binary Cache**: Eliminate repeated package downloads across fleet

## Technical Classification

### Project Type
- **Infrastructure as Code** (Infra)
- **Repository Structure**: Monolith
- **Architecture Pattern**: Impermanent Infrastructure
- **Scale**: Multi-host fleet management (3+ hosts)

### Primary Language & Framework
- **Base Language**: Nix (DSL for system configuration)
- **Operating System**: NixOS (25.05 unstable)
- **Package Manager**: Nix with Flakes
- **Filesystem**: ZFS with advanced features

## Technology Stack

### Core Infrastructure Components
| Component | Role | Rationale |
|-----------|------|-----------|
| **NixOS** | Base OS | Reproducible, declarative system configuration |
| **Nix Flakes** | Dependency Management | Hermetic builds, version pinning, reproducible environments |
| **ZFS** | Advanced Filesystem | Snapshots, cloning, data integrity, impermanence |
| **Disko** | Disk Layout | Declarative disk partitioning and ZFS layout |
| **nixos-anywhere** | Automated Deployment | Initial system installation automation |

### Management & Operations
| Component | Purpose | Integration Point |
|-----------|---------|-------------------|
| **sops-nix** | Secrets Management | Git-integrated encrypted secrets |
| **Home Manager** | User Configuration | Per-user package and dotfile management |
| **Attic** | Binary Cache | Local package caching for fleet optimization |
| **VirtualBox** | Development Environment | VM-based testing and development |

### Development & Quality Tools
| Tool | Function | Workflow Integration |
|------|----------|---------------------|
| **Nushell** | Shell Scripting | Modern replacement for Bash automation |
| **alejandra** | Code Formatting | Automated Nix code formatting |
| **statix** | Static Analysis | Nix-specific linting and error detection |
| **deadnix** | Dead Code Detection | Unused import and variable detection |

## Architecture Highlights

### Impermanent Infrastructure Innovation
The project implements a revolutionary approach to system management:

- **Golden Image Pattern**: Single read-only base system (`system/root`)
- **ZFS Clone Boot**: Instantaneous clones for fresh system state
- **Persistent Data Separation**: State moves to `/persist/` with automatic binding
- **Atomic Rollbacks**: System generation snapshots enable instant recovery

### Multi-Host Fleet Design
- **Control Node**: Deployment management and development environment
- **Cache Server**: Attic binary cache for fleet-wide optimization
- **Target Hosts**: Individual NixOS machines with role-based configuration
- **Unified Configuration**: Single repository for all hosts

### Roles & Profiles Architecture
Sophisticated modular system enables flexible host composition:
- **Profiles**: Single-purpose building blocks (services, features)
- **Roles**: High-level machine identities (common, nix-cache)
- **Hosts**: Composition of roles and profiles for specific machines

## Repository Structure

### Key Directories
- **`hosts/`**: Individual machine configurations (3 current hosts)
- **`modules/`**: Reusable NixOS configuration library
- **`bin/`**: Operational automation and fleet management scripts
- **`lib/`**: Nix helper functions and deployment logic
- **`secrets/`**: Encrypted secrets managed by sops-nix
- **`bmad/`**: BMAD Method development framework (extensive documentation)

### Operational Tools
- **Day 0 Deployment**: `./bin/day0-deploy <hostname> <ip>`
- **Configuration Testing**: `./bin/test-build <hostname>`
- **VM Management**: `./bin/vm-*-01.sh --create|--destroy`
- **Secrets Management**: `sops` command for encrypted file editing

## Development Workflow

### Getting Started
1. **Environment Setup**: `nix develop` (provides all tools)
2. **Configuration Testing**: `./bin/test-build <hostname>`
3. **Code Quality**: `alejandra . && statix check`
4. **Deployment**: `./bin/day0-deploy` for new machines

### Adding New Hosts
1. Copy existing host template
2. Generate unique machine ID: `./bin/gen-machine-id <hostname>`
3. Configure disk layout and network settings
4. Test locally before deployment
5. Deploy to target machine

### Best Practices
- **Test First**: Always validate configuration locally
- **Declarative Only**: Never use imperative package installation
- **Format & Lint**: Maintain code quality with automated tools
- **VM Testing**: Use VirtualBox for safe integration testing

## Current Fleet Status

### Active Hosts
1. **nixos-01**: Development and testing environment
2. **nix-cache**: Binary cache server (Attic infrastructure)
3. **orthanc**: Production services and applications

### Planned Expansion
- **Additional Hosts**: Template-based quick addition
- **Enhanced Roles**: Specialized machine roles
- **Service Expansion**: New service profiles
- **Automation**: Day-N fleet management with deploy-rs

## Quality & Standards

### Code Quality Assurance
- **Automated Formatting**: alejandra ensures consistent style
- **Static Analysis**: statix catches configuration issues
- **Dead Code Detection**: deadnix identifies unused code
- **Local Testing**: test-build validates configurations

### Documentation Standards
- **Comprehensive README**: 423-line main documentation
- **Development Guide**: Complete setup and workflow instructions
- **Architecture Documentation**: Technical deep-dive
- **Source Tree Analysis**: Detailed directory structure

## Innovation & Future

### Current Innovations
- **Impermanent Infrastructure**: **Implemented** ephemeral root filesystem with persistent state separation
- **Declarative Persistence**: ZFS datasets defined in Nix configuration
- **Unified Secrets**: Git-integrated encrypted secrets management
- **Fleet Automation**: Single-command deployment and management

### Roadmap Highlights
- **Ephemeral Home Directories**: Expand impermanent pattern to user home directories
- **Local Binary Cache**: Attic server for deployment optimization
- **Advanced Health Checks**: Comprehensive system validation
- **Enhanced VM Testing**: Automated integration testing pipeline

---

*Generated: 2025-10-31T20:44:32.334Z*  
*Project: MGK Fleet - Declarative NixOS Infrastructure*  
*Type: Impermanent Infrastructure with Multi-Host Fleet Management*