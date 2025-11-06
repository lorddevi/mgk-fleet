# Quest: Virtual Machine Management System

**Status:** Planning Document
**Created:** 2025-11-05
**Purpose:** Brainstorming and requirements for next-generation VM management

---

## Table of Contents

1. [Current State](#current-state)
2. [Problems Identified](#problems-identified)
3. [Future Vision](#future-vision)
4. [Portability Requirements](#portability-requirements)
5. [Provider Abstraction](#provider-abstraction)
6. [Configuration Evolution](#configuration-evolution)
7. [Technical Considerations](#technical-considerations)
8. [Implementation Strategy](#implementation-strategy)
9. [Decision Points](#decision-points)
10. [Research Topics](#research-topics)

---

## Current State

### Existing Implementation

**Script:** `nu-bin/vbox-admin`

**Functionality:**
- VirtualBox VM lifecycle management (create/destroy)
- Windows 11 desktop development environment
- Reads host-specific NUON config files
- Uses VBoxManage.exe command-line interface
- UWU output system for user feedback
- Verbosity levels (0-3)

**Configuration:**
```nuon
{
    vm_name: "nixos-01"
    iso_path: "C:\\Users\\LordDevi\\Downloads\\nixos-minimal-25.05.809873.9a094440e02a-x86_64-linux.iso"
    bridge_adapter_name: "Marvell AQtion 10Gbit Network Adapter"
    mac_address: "389669328f9e"
    pre_allocate: false
    ram_mb: 8192
    cpus: 4
    vdi_size_mb: 30720
    vm_folder: "C:\\Users\\LordDevi\\VirtualBox VMs"
}
```

**Workflow:**
1. **Create**: Destroys existing VM → Creates new VM → Starts from ISO → Boots into NixOS installer
2. **Destroy**: Powers off VM → Waits for shutdown → Unregisters and deletes

**Dependencies:**
- VirtualBox (VBoxManage.exe)
- Windows paths (backslashes)
- Host-specific configuration files
- NUON format parser

**Purpose:**
- Testing day-0 deployment scripts
- Development environment setup
- Temporary VM lifecycle management

---

## Problems Identified

### 1. Platform Lock-in

**Issue:** Hard-coded to Windows and VirtualBox

**Impact:**
- Won't work on Linux development environments
- Requires VirtualBox installation
- Platform-specific tools (VBoxManage.exe)
- Windows path conventions (backslashes)

**Future Need:** Multi-platform support (Linux, macOS, Windows)

### 2. Hypervisor Lock-in

**Issue:** Tightly coupled to VirtualBox

**Impact:**
- Cannot use preferred KVM/QEMU on Linux
- Vendor-specific features
- Different management commands per hypervisor

**Future Need:** Provider-agnostic management layer

### 3. Non-Portable Configuration

**Issue:** Configuration format and structure are VirtualBox-specific

**Impact:**
- Hard to switch between providers
- Configuration doesn't abstract provider differences
- Windows-specific paths embedded in config

**Future Need:** Provider-agnostic configuration format

### 4. Manual, Not Declarative

**Issue:** Script-based VM creation, not infrastructure-as-code

**Impact:**
- VM state not tracked in git
- No versioning of VM configurations
- Difficult to reproduce VM setups
- Not integrated with Nix configuration management

**Future Need:** Declarative VM definitions in version control

### 5. Development-Only Workflow

**Issue:** Designed for day-0 testing, not production

**Impact:**
- Not suitable for long-running VMs
- Doesn't integrate with NixOS deployment
- No integration with fleet management

**Future Need:** Support both ephemeral (testing) and persistent (production) VMs

### 6. Limited VM Management Features

**Issue:** Only create/destroy, no start/stop/suspend

**Impact:**
- Cannot pause VMs
- Cannot snapshot VMs
- Cannot manage running VMs
- Limited lifecycle management

**Future Need:** Full VM lifecycle management

---

## Future Vision

### Multi-Provider Virtual Machine Management

A unified command-line interface for managing virtual machines across different hypervisors and providers.

#### Core Principles

1. **Provider Agnosticism** - Same commands, different backends
2. **Declarative Configuration** - VMs defined in version-controlled files
3. **Nix Integration** - Seamless integration with NixOS configurations
4. **Multi-Platform** - Works on Linux, macOS, and Windows
5. **Cloud-Native Ready** - Can manage VMs on remote providers
6. **Infrastructure as Code** - Everything tracked in git

#### Command Structure

```bash
# Unified interface
vm-manager <command> [options] <vm-name>

# Commands
vm-manager create      # Create VM from definition
vm-manager destroy     # Destroy VM
vm-manager start       # Start VM
vm-manager stop        # Stop VM (graceful)
vm-manager pause       # Suspend VM
vm-manager resume      # Resume VM
vm-manager shell       # Connect to VM console
vm-manager list        # List all VMs
vm-manager status      # Show VM status

# Options
--provider     # kvm, virtualbox, libvirt, nixos-shell
--config       # Path to VM definition file
--dry-run      # Show what would be done
--verbose      # Verbose output
```

### Provider Examples

**KVM/QEMU (Linux)**
```bash
vm-manager create nixos-01 --provider kvm --config vms/nixos-01.yaml
vm-manager start nixos-01
vm-manager shell nixos-01
```

**VirtualBox (Cross-platform)**
```bash
vm-manager create nixos-01 --provider virtualbox --config vms/nixos-01.yaml
vm-manager start nixos-01
vm-manager shell nixos-01
```

**NixOS Shell (Lightweight)**
```bash
vm-manager create test-vm --provider nixos-shell --config vms/test-vm.yaml
vm-manager shell test-vm
```

---

## Portability Requirements

### 1. Execution Environment

**Current:** Windows 11 workstation with VirtualBox GUI tools

**Future Requirements:**
- **Linux Development** - Headless CLI operation
- **macOS Support** - Native virtualization (Apple Silicon/Intel)
- **Windows Support** - Keep VirtualBox option
- **Remote Management** - Manage VMs on remote servers
- **CI/CD Integration** - Automated VM creation for testing

### 2. Hypervisor Support

**Current:** VirtualBox only

**Future Requirements:**
- **KVM/QEMU** - Primary Linux hypervisor
- **VirtualBox** - Cross-platform compatibility
- **systemd-nspawn** - Lightweight container virtualization
- **libvirt** - Unified management layer
- **Cloud Providers** - AWS EC2, GCP, Azure (stretch goal)
- **Docker** - Container-based testing (stretch goal)

### 3. Storage Backends

**Current:** Local filesystem paths (Windows)

**Future Requirements:**
- **Local Filesystem** - QCOW2, VMDK, VDI images
- **ZFS Datasets** - Native ZFS integration
- **LVM** - Logical volume management
- **Ceph/Object Storage** - Distributed storage
- **NFS** - Network filesystem storage
- **Cloud Storage** - S3, GCS, Azure Blob (stretch goal)

### 4. Network Configurations

**Current:** Bridged adapter with specific adapter name

**Future Requirements:**
- **Bridged Networking** - VM gets IP on local network
- **NAT** - Default VM networking
- **Private Networks** - VM-to-VM communication
- **VLANs** - Tagged network segments
- **SDN** - Software-defined networking
- **Cloud Networking** - VPCs, security groups

### 5. Image Sources

**Current:** ISO files (local paths)

**Future Requirements:**
- **ISO Images** - Installation media
- **Cloud Images** - Pre-built OS images
- **Nix Builds** - Build images from Nix config
- **Base Templates** - Custom base images
- **Snapshots** - VM snapshots as base
- **Container Images** - Convert containers to VMs

### 6. Authentication

**Current:** No authentication (local-only)

**Future Requirements:**
- **SSH Keys** - Connect to VMs via SSH
- **Cloud Credentials** - AWS, GCP, Azure auth
- **libvirt Auth** - Authentication for libvirt
- **Certificate Management** - TLS for VM communication
- **Secrets Management** - Integration with SOPS/age

---

## Provider Abstraction

### Core Interface

```python
from abc import ABC, abstractmethod
from dataclasses import dataclass
from enum import Enum
from pathlib import Path
from typing import Optional, Dict, List

class VMState(Enum):
    CREATING = "creating"
    RUNNING = "running"
    STOPPED = "stopped"
    PAUSED = "paused"
    ERROR = "error"

@dataclass
class VMConfig:
    vm_name: str
    provider: str
    memory_mb: int
    cpus: int
    disk_size_gb: int
    base_image: Optional[Path] = None
    network_config: Optional[Dict] = None
    metadata: Optional[Dict] = None

class VMProvider(ABC):
    """Abstract base class for VM providers."""

    @abstractmethod
    def create_vm(self, config: VMConfig) -> None:
        """Create a VM from configuration."""
        pass

    @abstractmethod
    def destroy_vm(self, vm_name: str) -> None:
        """Destroy a VM."""
        pass

    @abstractmethod
    def start_vm(self, vm_name: str) -> None:
        """Start a VM."""
        pass

    @abstractmethod
    def stop_vm(self, vm_name: str, force: bool = False) -> None:
        """Stop a VM."""
        pass

    @abstractmethod
    def get_vm_state(self, vm_name: str) -> VMState:
        """Get VM state."""
        pass

    @abstractmethod
    def list_vms(self) -> List[str]:
        """List all VMs."""
        pass

    @abstractmethod
    def shell(self, vm_name: str) -> None:
        """Connect to VM console/shell."""
        pass
```

### Provider Implementations

**1. KVMProvider**
```python
class KVMProvider(VMProvider):
    """KVM/QEMU provider for Linux."""

    def __init__(self, connection: str = "qemu:///system"):
        self.connection = connection
        self.virsh = Virsh(connection)

    def create_vm(self, config: VMConfig) -> None:
        # Use libvirt/virsh to create VM
        pass
```

**2. VirtualBoxProvider**
```python
class VirtualBoxProvider(VMProvider):
    """VirtualBox provider for cross-platform."""

    def create_vm(self, config: VMConfig) -> None:
        # Use VBoxManage to create VM
        pass
```

**3. NixOSShellProvider**
```python
class NixOSShellProvider(VMProvider):
    """NixOS Shell provider for lightweight VMs."""

    def create_vm(self, config: VMConfig) -> None:
        # Use nixos-shell to create VM
        pass
```

---

## Configuration Evolution

### Current Format (NUON)

```nuon
{
    vm_name: "nixos-01"
    iso_path: "C:\\Users\\LordDevi\\Downloads\\nixos-minimal-25.05.809873.9a094440e02a-x86_64-linux.iso"
    bridge_adapter_name: "Marvell AQtion 10Gbit Network Adapter"
    mac_address: "389669328f9e"
    pre_allocate: false
    ram_mb: 8192
    cpus: 4
    vdi_size_mb: 30720
    vm_folder: "C:\\Users\\LordDevi\\VirtualBox VMs"
}
```

### Future Format (YAML)

```yaml
# vms/nixos-01.yaml

# VM Identity
vm_name: nixos-01
description: "NixOS development VM for fleet testing"

# Provider Selection
provider:
  type: kvm  # kvm, virtualbox, libvirt, nixos-shell
  connection: qemu:///system  # Provider-specific connection

# Hardware Configuration
hw_config:
  memory_mb: 8192
  cpus: 4
  firmware: efi  # bios, efi
  graphics:
    type: vnc
    display: :1

# Storage Configuration
storage:
  disks:
    - name: root
      size_gb: 30
      format: qcow2
      backend: zfs  # filesystem, zfs, lvm, ceph
      pool: rpool/vms
  cdrom:
    source: https://channels.nixos.org/nixos-unstable/latest-nixos-minimal-x86_64-linux.iso
    # OR local file
    # source: /var/lib/libvirt/images/nixos-minimal.iso

# Network Configuration
network:
  interfaces:
    - name: eth0
      type: bridge  # bridge, nat, private, vlan
      bridge_name: br0
      # OR for VLAN
      # vlan_id: 100
      # OR for private network
      # network_name: vm_private

# Boot Configuration
boot:
  order: [cdrom, disk]  # cdrom, disk, network
  kernel: ""  # Optional: custom kernel
  initrd: ""  # Optional: custom initrd
  cmdline: ""  # Optional: kernel parameters

# NixOS Integration
nixos:
  configuration: ../hosts/nixos-01  # Path to NixOS config
  flake: .  # Flake input for configuration
  channel: nixos-unstable  # NixOS channel to use

# Metadata
metadata:
  owner: Lord
  created: 2025-11-05
  tags:
    - development
    - nixos
    - fleet
  notes: "Used for testing day-0 deployment workflows"

# Lifecycle
lifecycle:
  ephemeral: true  # true = delete on shutdown, false = persistent
  snapshot_on_create: true  # Create snapshot before modifications
  auto_start: false  # Auto-start with host
  auto_delete: false  # Delete when system shuts down
```

### Configuration Hierarchy

```
configs/
├── providers/
│   ├── default.yaml        # Default provider settings
│   ├── kvm.yaml           # KVM provider configuration
│   ├── virtualbox.yaml    # VirtualBox provider configuration
│   └── nixos-shell.yaml   # NixOS Shell configuration
│
├── profiles/
│   ├── nixos-development.yaml    # Base NixOS dev profile
│   ├── nixos-production.yaml     # Base NixOS prod profile
│   └── base-linux.yaml           # Generic Linux profile
│
├── vms/
│   ├── nixos-01.yaml             # Individual VM configs
│   ├── nix-cache.yaml
│   └── test-vm.yaml
│
└── networks/
    ├── default.yaml              # Network definitions
    └── fleet-networks.yaml
```

### Configuration Inheritance

```yaml
# vms/nixos-01.yaml
inherits:
  - profiles/nixos-development.yaml
  - providers/kvm.yaml

# Override specific settings
vm_name: nixos-01
nixos:
  configuration: ../hosts/nixos-01
storage:
  disks:
    - name: root
      size_gb: 50  # Override inherited size
```

---

## Technical Considerations

### 1. State Management

**Current:** No state tracking

**Future Requirements:**
- Track VM state in configuration management
- Store state in git or database
- Detect configuration drift
- Support VM snapshots
- Track VM history

**Implementation Options:**
- **Git-based** - Store state as commits
- **SQLite** - Local state database
- **etcd/consul** - Distributed state store
- **YAML State Files** - Mirror of config with status

### 2. Image Management

**Current:** Direct ISO usage

**Future Requirements:**
- Base image lifecycle management
- Image caching
- Image building from Nix
- Image deduplication
- Image templates

**Approaches:**
```yaml
# Image sources
images:
  nixos_unstable:
    type: nix_build
    system: x86_64-linux
    configuration: nixosConfigurations.config.system.build.awsImage

  nixos_stable:
    type: nix_build
    system: x86_64-linux
    configuration: nixosConfigurations.config.system.build.qcow2

  ubuntu_focal:
    type: cloud_image
    source: https://cloud-images.ubuntu.com/focal/current/focal-server-cloudimg-amd64.img
    format: qcow2
```

### 3. Snapshot Management

**Current:** No snapshot support

**Future Requirements:**
- Create snapshots before changes
- List snapshots
- Revert to snapshots
- Delete snapshots
- Automatic snapshot scheduling

**Integration Points:**
- Provider-specific snapshot APIs
- ZFS snapshot integration
- LVM snapshot support
- Backup system integration

### 4. Resource Management

**Current:** Fixed resources defined in config

**Future Requirements:**
- Dynamic resource allocation
- Resource limits/quotas
- Resource usage monitoring
- Auto-scaling (future)
- Resource scheduling

### 5. Integration with Nix

**Current:** External to Nix configuration

**Future Requirements:**
- Define VMs in Nix
- Build VM images with Nix
- Deploy VM configs with Nix
- Version control for VM definitions
- Reproducible VM builds

**Nix Integration Example:**
```nix
# nixos/vm-configurations.nix
{
  fleet-vms = {
    nixos-01 = {
      config = { pkgs, ... }: {
        # VM-specific NixOS configuration
        services.openssh.enable = true;
        users.users.admin = {
          initialPassword = "changeme";
        };
      };
      memory = 8192;
      cores = 4;
      diskSize = 30720;
    };
  };
}
```

### 6. CI/CD Integration

**Current:** Manual execution

**Future Requirements:**
- Create VMs from CI
- Run tests in VMs
- Destroy VMs after tests
- Parallel VM creation
- VM test pipelines

**GitHub Actions Example:**
```yaml
- name: Create Test VM
  run: |
    vm-manager create test-vm --provider kvm --config .ci/vm-config.yaml
    vm-manager shell test-vm -- command
    vm-manager destroy test-vm
```

### 7. Multi-Tenancy

**Current:** Single user

**Future Requirements:**
- User isolation
- Resource quotas per user
- Project-based VM management
- Access control
- Audit logging

---

## Implementation Strategy

### Phase 1: Minimal Refactor (NOW)

**Goal:** Get working Python version of current script

**Scope:**
- Port nu-bin/vbox-admin to Python
- Keep VirtualBox-specific
- Keep Windows paths
- Add Click + UWU + type hints
- Add comprehensive tests
- Document limitations

**Deliverables:**
- `py-bin/vbox-admin.py` - Working Python version
- Tests for all functionality
- Documentation noting "development/testing only"

**Timeline:** 1-2 days

**Rationale:**
- Immediate need for development
- No blocking decisions
- Learn from real usage before designing v2.0

### Phase 2: Provider Abstraction (FUTURE)

**Goal:** Design provider-agnostic interface

**Scope:**
- Define VMProvider abstract base class
- Implement KVM provider
- Implement VirtualBox provider (maintained)
- Test provider switching
- Document design

**Deliverables:**
- Provider abstraction layer
- Provider documentation
- Migration guide from v1 to v2

**Timeline:** 1-2 weeks (part-time)

**Prerequisites:**
- Usage of v1 in real development
- Identified pain points
- Clear requirements

### Phase 3: Configuration Redesign (FUTURE)

**Goal:** Provider-agnostic configuration format

**Scope:**
- Design YAML configuration format
- Implement configuration validation
- Support configuration inheritance
- Migration from NUON/JSON

**Deliverables:**
- Configuration specification
- Validation tooling
- Migration scripts

**Timeline:** 1 week

### Phase 4: Advanced Features (FUTURE)

**Goal:** Full-featured VM management

**Scope:**
- Snapshot management
- State tracking
- Image management
- Nix integration
- CI/CD integration

**Deliverables:**
- Complete VM management system
- Integration with Nix
- CI/CD examples

**Timeline:** 2-4 weeks

---

## Decision Points

### Decision 1: Primary Hypervisor

**Options:**
1. **KVM/QEMU** - Preferred for Linux, requires libvirt
2. **libvirt** - Unified layer over KVM, Xen, LXC
3. **VirtualBox** - Keep for cross-platform
4. **Proxmox VE** - Enterprise solution

**Recommendation:** Start with KVM + libvirt for Linux, keep VirtualBox for Windows compatibility

**Rationale:**
- KVM is industry standard for Linux
- libvirt provides unified API
- VirtualBox needed for Windows/macOS development
- Proxmox may be overkill initially

### Decision 2: Configuration Format

**Options:**
1. **YAML** - Human-readable, supports comments
2. **TOML** - Simple, ini-like
3. **JSON** - Standard, but no comments
4. **Nix** - Integrated with Nix config
5. **HCL** - HashiCorp Configuration Language

**Recommendation:** YAML

**Rationale:**
- Supports comments (important for documentation)
- Widely used (Kubernetes, Ansible)
- Good tooling support
- Hierarchical structure matches needs

### Decision 3: State Storage

**Options:**
1. **Git** - Configuration in git, state in metadata
2. **SQLite** - Local database for state
3. **etcd** - Distributed key-value store
4. **Consul** - Service discovery and KV
5. **Filesystem** - State files in directory

**Recommendation:** Start with SQLite, evolve to distributed if needed

**Rationale:**
- SQLite is simple and reliable
- Can evolve to PostgreSQL if needed
- No external dependencies initially
- Good tooling support

### Decision 4: Nix Integration Level

**Options:**
1. **External** - VM mgmt separate from Nix config
2. **Integrated** - VMs defined in Nix
3. **Built** - VM images built with Nix
4. **Deployed** - VM configs deployed with Nix

**Recommendation:** Start with external, move to integrated/built

**Rationale:**
- Faster to implement
- Can evolve as needs become clear
- Nix integration is complex
- May not need full integration

### Decision 5: Provider Implementation Priority

**Options:**
1. KVM first (Linux primary)
2. VirtualBox first (current dev)
3. libvirt first (unified API)
4. All at once

**Recommendation:** KVM first, then libvirt wrapper

**Rationale:**
- KVM is preferred platform
- libvirt provides abstraction for other providers
- VirtualBox can be added later
- Spreading too thin is risky

### Decision 6: Management API

**Options:**
1. **CLI Only** - Command-line interface
2. **REST API** - HTTP API for web UI
3. **gRPC** - High-performance API
4. **Library** - Python library for integration

**Recommendation:** CLI first, add REST API if needed

**Rationale:**
- CLI is sufficient for initial use
- Easier to implement
- Can always add API later
- Most workflows are CLI-based

---

## Research Topics

### 1. libvirt Integration

**Questions:**
- How to use libvirt from Python?
- What are best practices for libvirt state management?
- How to handle libvirt authentication?
- How to integrate with existing libvirt setups?

**Resources:**
- libvirt Python bindings: https://libvirt.org/docs.html
- Python libvirt examples
- libvirt cloud-init integration

### 2. nixos-shell Evaluation

**Questions:**
- How does nixos-shell work?
- Can it replace VirtualBox for dev workflows?
- What are its limitations?
- How to integrate with existing tooling?

**Resources:**
- GitHub: https://github.com/Mic92/nixos-shell
- Documentation and examples
- Community usage patterns

### 3. QEMU vs libvirt

**Questions:**
- When to use QEMU directly vs through libvirt?
- What features does libvirt add?
- Performance implications?
- Complexity trade-offs?

### 4. VM Image Management

**Questions:**
- Best practices for VM image caching?
- How to build images from Nix?
- Image deduplication strategies?
- Snapshot management approaches?

**Resources:**
- NixOS image building documentation
- Cloud image best practices
- ZFS snapshot integration

### 5. Network Virtualization

**Questions:**
- How to manage virtual networks?
- How to integrate with SDN?
- Network troubleshooting in VMs?
- Multi-tenant network isolation?

### 6. Cloud Provider SDKs

**Questions:**
- AWS EC2 Python SDK (boto3)
- GCP Compute Engine Python SDK
- Azure Compute Python SDK
- Multi-cloud abstraction libraries?

---

## References

### Tools to Investigate

- **nixos-shell**: https://github.com/Mic92/nixos-shell
- **libvirt**: https://libvirt.org/
- **virt-manager**: https://virt-manager.org/
- **Vagrant**: https://www.vagrantup.com/
- **Terraform**: https://www.terraform.io/
- **Ansible**: https://www.ansible.com/
- **Packer**: https://www.packer.io/

### Documentation

- **QEMU**: https://www.qemu.org/documentation/
- **KVM**: https://www.linux-kvm.org/page/Documents
- **VirtualBox**: https://www.virtualbox.org/wiki/Documentation
- **NixOS**: https://nixos.org/manual/

### Example Projects

- NixOps (deprecated but informative)
- colmena (NixOS deployment)
- flakes (Nix 2.0)
- home-manager

---

## Summary

The current VM management system solves an immediate need (day-0 testing) but has several limitations:

1. **Platform lock-in** (Windows/VirtualBox only)
2. **Not portable** (hard-coded paths, Windows-specific)
3. **Not declarative** (script-based, not tracked in git)
4. **Limited features** (only create/destroy, no lifecycle)
5. **Dev-only** (not suitable for production)

The future system should:

1. **Support multiple providers** (KVM, VirtualBox, libvirt, nixos-shell)
2. **Be declarative** (everything in version control)
3. **Integrate with Nix** (build images, deploy configs)
4. **Be portable** (work on Linux, macOS, Windows)
5. **Support both dev and production** (ephemeral and persistent VMs)

**Immediate Action:** Refactor current script to Python with minimal changes

**Future Work:** Design provider abstraction layer and configuration format

**Key Decision:** Primary hypervisor (recommend KVM + libvirt)

**Success Criteria:** Same functionality, better code quality, clear upgrade path

---

## Next Steps

1. ✅ **Done**: Document current state and future vision
2. **Now**: Minimal refactor to Python
3. **Next Week**: Research provider options
4. **Next Month**: Design provider abstraction
5. **Future**: Implement abstraction layer
6. **Future**: Advanced features (snapshots, Nix integration)

---

**Remember:** Perfect is the enemy of good. Start simple, iterate based on real usage.
