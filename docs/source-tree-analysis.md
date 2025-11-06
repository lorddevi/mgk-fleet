# Source Tree Analysis - MGK Fleet

## Overview
**Project:** MGK Fleet - Declarative NixOS Systems  
**Type:** Infrastructure as Code Monolith  
**Architecture:** Multi-host NixOS fleet management with impermanent infrastructure

## Directory Structure

```
/home/ld/proj/mgk-fleet/
├── flake.nix                     # Main entry point - defines all NixOS systems
├── .sops.yaml                    # Secrets management configuration
├── README.md                     # Comprehensive project documentation (423 lines)
│
├── bin/                          # Operational automation scripts
│   ├── day0-deploy              # Deploy NixOS to new machines (destructive)
│   ├── test-build               # Test NixOS configuration locally
│   ├── explore-config           # Inspect evaluated NixOS configuration
│   ├── gen-machine-id           # Generate unique machine ID
│   ├── list-hosts               # List available hosts
│   ├── deploy                   # Day-N deployment (planned)
│   ├── vm-nixos-01              # VirtualBox VM management
│   ├── vm-nix-cache             # Binary cache VM management
│   ├── attic-*                  # Attic binary cache management
│   ├── functions/               # Reusable script modules
│   └── tests/                   # Script testing and validation
│
├── hosts/                        # Individual host configurations
│   ├── common/                  # Shared base configuration
│   │   ├── default.nix         # Core system imports
│   │   ├── bootloader.nix      # Boot configuration
│   │   ├── localization.nix    # Locale settings
│   │   ├── nix-daemon.nix      # Nix daemon configuration
│   │   ├── pkgs-base.nix       # Base system packages
│   │   └── users.nix           # User management
│   │
│   ├── nixos-01/               # Test/development machine
│   │   ├── default.nix         # Host-specific configuration
│   │   ├── disk.nix           # ZFS disk layout
│   │   ├── vbox-config.nuon   # VirtualBox configuration
│   │   └── secrets/           # Host-specific secrets
│   │       └── machine-id
│   │
│   ├── nix-cache/              # Binary cache server
│   │   ├── default.nix
│   │   ├── disk.nix
│   │   ├── vbox-config.nuon
│   │   └── secrets/
│   │       ├── machine-id
│   │       └── attic/attic-server.jwt
│   │
│   └── orthanc/                # Production machine
│       ├── default.nix
│       ├── disk.nix
│       └── secrets/machine-id
│
├── lib/                         # Nix helper functions and automation
│   ├── hosts.nix               # Dynamic host configuration generator
│   ├── deployment.nix          # Deployment logic
│   └── scripts/                # Shell script helpers
│       └── attic-config-server
│
├── modules/                     # Reusable NixOS configuration library
│   ├── nixos/                  # Operating system modules
│   │   ├── roles/              # High-level machine roles
│   │   │   ├── common.nix      # Base role (required by all)
│   │   │   └── nix-cache.nix   # Binary cache server role
│   │   │
│   │   └── profiles/           # Modular configuration building blocks
│   │       ├── common/         # Universal base configuration
│   │       │   ├── default.nix         # Common imports
│   │       │   ├── network.nix         # Network configuration
│   │       │   ├── persistence.nix     # ZFS persistence management
│   │       │   ├── root-disk-profile.nix # ZFS layout definition
│   │       │   └── ssh.nix            # SSH service configuration
│   │       │
│   │       ├── features/       # Cross-cutting capabilities
│   │       │   ├── attic-client.nix   # Attic cache client
│   │       │   └── virtualbox-guest.nix # VirtualBox guest tools
│   │       │
│   │       └── services/       # Individual services
│   │           └── attic-server.nix   # Attic cache server
│   │
│   └── home-manager/           # User environment configurations
│       ├── common/             # Shared user configs
│       │   ├── default.nix     # Common imports
│       │   └── attic-admin.nix # Attic administrative tools
│       ├── ld/                 # Primary user (ld) configuration
│       └── root/               # Root user configuration
│
├── overlays/                    # Nix package overlays
│   └── default.nix
│
├── secrets/                     # Encrypted secrets (managed by sops-nix)
│   └── age.key.asc            # Encrypted age private key
│
└── bmad/                        # BMAD Method development framework
    ├── _cfg/                   # Configuration manifests
    ├── bmb/                    # Builder module
    ├── bmm/                    # Business methodology module
    ├── cis/                    # Creative problem solving module
    └── core/                   # Core framework components
```

## Critical Folders

### Entry Points
- **`flake.nix`** - Primary entry point defining all `nixosConfigurations`
- **`lib/hosts.nix`** - Dynamic generation of host configurations
- **`hosts/common/default.nix`** - Base configuration shared by all hosts

### Host-Specific Configurations
- **`hosts/[hostname]/`** - Individual machine configurations
- **`hosts/[hostname]/disk.nix`** - ZFS layout and disk configuration per host
- **`hosts/[hostname]/secrets/`** - Host-specific secrets and identifiers

### Reusable Modules
- **`modules/nixos/roles/`** - High-level machine identities (common, nix-cache)
- **`modules/nixos/profiles/common/`** - Universal base configuration
- **`modules/nixos/profiles/services/`** - Individual service configurations

### Operational Tools
- **`bin/`** - Fleet management and deployment automation
- **`bin/tests/`** - Validation and testing scripts

## Integration Points

### Multi-Part Architecture Integration
This project is a **monolith** but contains a sophisticated multi-component infrastructure:

1. **Control Node** - Runs deployment scripts and manages fleet
2. **Nix Cache Server** - Centralized binary cache for faster deployments
3. **Target Hosts** - Individual NixOS machines (nixos-01, orthanc)

### Service Integration
- **Attic** - Binary cache serving all fleet machines
- **ZFS** - Shared filesystem technology across all hosts
- **sops-nix** - Unified secrets management
- **VirtualBox** - Development and testing environment

## Development Workflow

### Host Creation Process
1. **Generate Configuration** - Copy existing host template
2. **Create Machine ID** - `./bin/gen-machine-id [hostname]`
3. **Configure Host** - Edit `disk.nix` and `default.nix`
4. **Test Build** - `./bin/test-build [hostname]`
5. **Deploy** - `./bin/day0-deploy [hostname] [ip-address]`

### Configuration Philosophy
- **Declarative First** - All configuration in Nix code
- **Modular Design** - Roles and profiles pattern
- **Impermanence** - Ephemeral root with persistent state separation
- **Automated Testing** - Local builds before deployment

---

*Generated: 2025-10-31T20:41:20.563Z*  
*Source: Exhaustive scan of /home/ld/proj/mgk-fleet*