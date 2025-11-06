# Development Guide - MGK Fleet

## Prerequisites

### Required Software
- **Nix** (2.4+): Package manager and build system
  - Install: `sh <(curl -L https://nixos.org/nix/install) --daemon`
  - Version: Configured for Nix 2.4+ in `etc/statix.toml`

- **NixOS** (optional but recommended): For development on target system
- **Git**: Version control
- **VirtualBox**: For VM-based testing and development

### Development Environment Setup

#### 1. Clone Repository
```bash
git clone <repository-url>
cd mgk-fleet
```

#### 2. Enable Nix Flakes
Add to `~/.config/nix/nix.conf`:
```ini
experimental-features = nix-command flakes
```

#### 3. Enter Development Shell
```bash
nix develop
```
This provides all required tools including:
- `nixos-anywhere` (deployment tool)
- `attic-client` (binary cache client)
- `sops` (secrets management)
- `age` (encryption tool)
- `jq`, `git`, `openssl`
- `fd`, `ripgrep` (file utilities)
- `alejandra` (Nix formatter)
- `deadnix`, `statix` (Nix linters)
- `nushell` (shell, replaces bash)

#### 4. Secrets Access
To decrypt and edit secrets:
```bash
sops <filename>    # Edit encrypted files
```

### Environment Configuration

#### Machine IDs
Each host requires a unique machine ID:
```bash
./bin/gen-machine-id <hostname>
```

#### Local Testing
For testing with VirtualBox VMs:
```bash
# Create test VM
./bin/vm-nixos-01.sh --create
./bin/vm-nix-cache.sh --create

# Destroy test VMs when done
./bin/vm-nixos-01.sh --destroy
./bin/vm-nix-cache.sh --destroy
```

## Build Commands

### Local Configuration Testing
```bash
# Test build for specific host
./bin/test-build <hostname>

# Example:
./bin/test-build nixos-01
./bin/test-build nix-cache
./bin/test-build orthanc
```

### Configuration Exploration
```bash
# Explore evaluated configuration
./bin/explore-config <hostname>

# Explore specific option
./bin/explore-config nixos-01 networking.hostname

# List available hosts
./bin/list-hosts
```

### Nix Operations
```bash
# Update flake dependencies
nix flake update

# Build host configuration without deploying
nix build .#nixosConfigurations.<hostname>.config.system.build.toplevel

# Test configuration evaluation
nix eval .#nixosConfigurations.<hostname>.config
```

## Run Commands

### Deployment Operations

#### Day 0 Deployment (New Machine)
```bash
./bin/day0-deploy <hostname> <ip-address>
```
**Warning:** This is a destructive operation that wipes target disks.

#### Day N Updates (Planned)
```bash
./bin/deploy <hostname>          # Deploy to specific host
./bin/deploy --tag web-server    # Deploy to hosts with specific tag
```

### Binary Cache Management
```bash
# Populate cache with current configurations
./bin/attic-push

# Update client configurations
./bin/attic-fetch-client-keys
```

## Testing Approach

### Configuration Validation
```bash
# Basic validation
./bin/test-build <hostname>

# Detailed exploration
./bin/explore-config <hostname>
```

### VM Testing
1. Create test VMs using `bin/vm-*.sh` scripts
2. Test Day 0 deployment on VMs
3. Validate system state after deployment

### Script Testing
Located in `bin/tests/`:
```bash
# Run script tests
./bin/tests/lint-bash          # Lint bash scripts
# Additional test scripts as they are added
```

### Nix Linting
```bash
# Format Nix code
alejandra .

# Lint for issues
statix check

# Find unused imports
deadnix --recursive
```

## Common Development Tasks

### Adding a New Host
1. **Create Host Directory:**
   ```bash
   cp -r hosts/nixos-01 hosts/new-server
   ```

2. **Generate Machine ID:**
   ```bash
   ./bin/gen-machine-id new-server
   ```

3. **Configure Host:**
   - Edit `hosts/new-server/default.nix` (hostname, network)
   - Edit `hosts/new-server/disk.nix` (disk layout, reserved space)
   - Add secrets to `hosts/new-server/secrets/`

4. **Test Configuration:**
   ```bash
   ./bin/test-build new-server
   ```

5. **Deploy (when ready):**
   ```bash
   ./bin/day0-deploy new-server <ip-address>
   ```

### Modifying Existing Configuration
1. **Identify affected module** in `modules/nixos/profiles/`
2. **Test locally:**
   ```bash
   ./bin/test-build <affected-host>
   ```
3. **Validate with linters:**
   ```bash
   alejandra .
   statix check
   deadnix --recursive
   ```
4. **Deploy to test environment first**
5. **Deploy to production**

### Adding Packages
- **System packages**: Add to relevant profile in `modules/nixos/profiles/`
- **User packages**: Add to `modules/home-manager/ld/default.nix`
- **Development tools**: Available in `nix develop` shell

### Secrets Management
1. **Generate new secrets** before deployment
2. **Edit existing secrets:**
   ```bash
   sops hosts/<hostname>/secrets/secret-file
   ```
3. **Ensure secrets are in `.sops.yaml` pattern** (`.secrets.yaml`)

## Development Workflow

### 1. Configuration Changes
- Modify Nix files in `modules/` or `hosts/`
- Test locally: `./bin/test-build <hostname>`
- Format code: `alejandra .`
- Lint: `statix check && deadnix --recursive`
- Deploy to test environment
- Deploy to production

### 2. Script Development
- Modify scripts in `bin/`
- Add tests to `bin/tests/`
- Run tests: `./bin/tests/*`
- Format shell code (follow project conventions)

### 3. Adding New Dependencies
1. Update `flake.nix` inputs
2. Run `nix flake update`
3. Test builds with new dependencies
4. Update documentation

## Architecture-Specific Development

### Roles and Profiles Pattern
- **Profiles** (`modules/nixos/profiles/`): Single-purpose configurations
- **Roles** (`modules/nixos/roles/`): High-level machine identities
- **Hosts** (`hosts/`): Composed from roles and profiles

### Impermanent Infrastructure
- **Golden Image**: `system/root` ZFS dataset
- **Live System**: `system/live` ZFS clone
- **Persistence**: ZFS datasets under `safe/` and `user/` hierarchies
- **State Location**: `/persist/` directory contains all persistent data

### ZFS Development Considerations
- Modify disk layouts in `hosts/*/disk.nix`
- Test ZFS configuration in VM before production
- Remember: ZFS pools named after hostnames
- Dataset hierarchy must match documented structure

## Troubleshooting

### Build Failures
```bash
# Detailed error output
./bin/test-build <hostname> 2>&1 | tee build.log

# Explore configuration
./bin/explore-config <hostname> <failing-option>
```

### Deployment Issues
- Ensure target machine is reachable at specified IP
- Verify machine has network access for initial install
- Check VirtualBox VM network configuration
- Validate ZFS layout before deployment

### VM Issues
```bash
# Recreate test VM
./bin/vm-nixos-01.sh --destroy
./bin/vm-nixos-01.sh --create
```

### Secrets Access
- Ensure GPG key is available for decryption
- Check `.sops.yaml` configuration
- Verify age key is properly encrypted

## Performance Considerations

### Binary Cache
- Use local cache to avoid re-downloading packages
- Populate cache: `./bin/attic-push`
- Client configuration automatic when using fleet configs

### Build Optimization
- Test configuration locally first
- Use flakes for reproducible builds
- Leverage Nix's incremental building

---

*Generated: 2025-10-31T20:42:24.574Z*  
*Based on: Exhaustive analysis of mgk-fleet configuration*