# MGK Fleet

## Overview

`mgk-fleet` is the central source of truth for declaratively managing all NixOS installations, from bare-metal servers to virtual machines. It is a Git repository built around the Nix Flakes ecosystem to ensure reproducible, testable, and automated deployments.

The name is a combination of "MGK," a personal project brand, and "Fleet," referring to the collection of machines this repository will control.

## Core Goals

*   **Declarative Management:** Every aspect of a machine's configuration, from disk partitioning to installed software, will be defined as code in this repository.
*   **Automated Installation (Day 0):** Provide a robust, repeatable system for installing NixOS on new bare-metal machines or virtual machines from scratch.
*   **Centralized Fleet Management (Day N):** Push updates to the entire fleet (or subsets of it) from this single repository, without needing to manually log in to each machine.
*   **Reproducibility:** Combine the power of NixOS generations for atomic software rollbacks and ZFS snapshots for atomic data rollbacks.
*   **Impermanence:** Configure systems with an "ephemeral root," where the core OS is reset to a pristine, known-good state on every boot, with persistent data mounted into specific locations.

## Technology Stack

This project uses a curated set of "Nix-native" tools, chosen to work together seamlessly.

### Nix Flakes

Flakes are the core of this project. The `flake.nix` file serves as the main entry point and defines the entire host inventory in the `nixosConfigurations` output. This provides a hermetic, reproducible evaluation for all configurations.

### Disko

All disk layouts are defined declaratively using `disko`. This allows for complex partitioning schemes, including ZFS on root, to be codified and applied automatically during installation, replacing imperative `parted` or `zfs` commands.

### `nixos-anywhere`

For the initial "Day 0" installation, `nixos-anywhere` is used. It is a one-time command run from a controller that connects to a target machine running the NixOS installer, wipes the disks, applies the `disko` layout, and installs the OS as defined in our flake. The `bin/day0-deploy` script provides a user-friendly wrapper for this tool.

### Nushell

This project is actively transitioning its primary administration and workflow scripts (in the `bin/` directory) from Bash to Nushell. Nushell is chosen for its robust structured data handling, modern syntax, and improved maintainability over traditional shell scripting. This allows for the creation of clearer, less brittle, and more powerful automation tools.

## Persistence Philosophy

Given the project's use of an ephemeral root filesystem, managing state that needs to persist across reboots is critical. We follow a prioritized list of methods to achieve this:

1.  **Declarative Configuration:** The preferred method. Whenever possible, use a NixOS option to tell a service where to store its persistent data. The `persistence.nix` module uses this for SSH host keys, explicitly setting their path to `/persist/etc/ssh`. This is the cleanest and most integrated approach.

2.  **Automatic ZFS Datasets:** For directories of state (like `/var/log`), the `root-disk-profile.nix` module defines corresponding ZFS datasets under the `safe` parent dataset (e.g., `safe/var/log`). These datasets are automatically mounted at their correct locations on the root filesystem (e.g., `safe/var/log` is mounted to `/var/log`). Crucially, the `persistence.nix` module then creates a reverse bind mount from `/var/log` to `/persist/var/log`. This ensures that all persisted data is also represented under the `/persist` directory, acting as a "junk drawer" or central reference point for future tooling and auditing to easily identify all persistent state on the system.

3.  **Declarative State Linking:** For cases where a service's state files are relocated directly into `/persist` via a NixOS option, this feature creates symbolic links from the standard filesystem path to the actual file location. This ensures compatibility with external tools. This is managed via the `mgk.persistence.links` option.

    ```nix
    # Example in ssh.nix
    mgk.persistence.links = [
      {
        destination = "/etc/ssh/ssh_host_ed25519_key";
        source      = "/persist/etc/ssh/ssh_host_ed25519_key";
      }
    ];
    ```

## Secrets Management

This project uses `sops-nix` to manage secrets, allowing them to be safely stored in the Git repository in an encrypted format.

**Note:** This system is planned but not yet fully implemented. This section describes the intended workflow.

The security model is based on a two-tiered key hierarchy:
1.  **Master GPG Key:** A personal GPG key (stored outside the repository) is the master key that has permission to decrypt all secrets.
2.  **Age Key:** An `age` keypair is generated specifically for this repository. The **private key** is encrypted using the **Master GPG Key** and stored in the repository as `secrets/age.key.asc`. This encrypted `age` private key is then used by `sops-nix` to encrypt and decrypt other secrets within the repository. This allows the repository to be shared while keeping secrets secure, as only someone with access to the Master GPG Key can decrypt the `age` private key, and thus access other secrets.

The standard workflow for editing a secret is to use the command `sops <filename>`, which will decrypt the file, open it in your default editor, and automatically re-encrypt it upon saving. A planned `encrypt-fleet` script (detailed in the Roadmap) will serve as a pre-push safety check to ensure no unencrypted secrets are ever committed.

## ZFS Layout

This project uses a specific ZFS layout to enable impermanence and provide clear separation between system state, persistent data, and the OS itself. The layout is defined declaratively in the `modules/nixos/profiles/common/root-disk-profile.nix` module.

```
<hostname>/
├── local/
│   └── nix
├── reserved/
├── safe/
│   ├── etc/
│   ├── persist/
│   ├── var/
│   │   ├── db
│   │   ├── lib
│   │   └── log
│   └── ...
├── system/
│   ├── blank
│   └── root
└── user/
    ├── home/
    │   ├── ld
    │   └── root
```

### Design Principles

*   **Pool Name:** The root pool is always named after the machine's hostname (e.g., `orthanc`).
*   **Parent Datasets:** The top-level datasets (`local`, `reserved`, `safe`, `system`, `user`) are unmounted containers used for organization.
*   **`local`:** This dataset's only purpose is to house `local/nix`, which holds the Nix Store. This is the most critical persistent dataset, as it contains all the software for every generation of the system.
*   **`reserved`:** This is an empty dataset with a `refreservation` set on it. Its purpose is to "reserve" a portion of the disk space to prevent the pool from filling up beyond 80%, which can cause significant ZFS performance degradation. The size is configured manually per-host via the `reservedSpace` variable in the host's `disk.nix` file.
*   **`safe`:** This dataset is the parent for all **system state** that needs to persist across reboots. The hierarchy within `safe` mirrors the root filesystem structure (e.g., state for `/var/lib` is stored in the `safe/var/lib` dataset). The `persistence.nix` module automatically mounts these datasets to their correct locations.
*   **`user`:** This dataset is the parent for all persistent user data, primarily home directories. This keeps user state logically separate from system state.
*   **`system`:** This dataset contains the operating system itself and is the key to the impermanence feature. `system/root` serves as the pristine "golden image," while `system/live` is the actual, temporary root filesystem the machine boots from.

## Impermanence Mechanism

The ephemeral root feature is achieved via a ZFS clone mechanism orchestrated by a script that runs from the `initrd` on every boot.

1.  **Golden Image:** The `system/root` dataset contains the base NixOS installation. It is the pristine "golden image."
2.  **Boot Process:** On every boot, the `initrd` script (`ephemeral-boot.sh` in `root-disk-profile.nix`) performs the following actions:
    a. It ensures the ZFS pool is imported.
    b. It destroys any leftover `system/live` dataset and `@blank` snapshot from the previous boot.
    c. It takes a new, instantaneous snapshot of the golden image: `system/root@blank`.
    d. It creates a writable clone of that snapshot named `system/live`. This clone becomes the new root filesystem. This is an instantaneous, nearly zero-cost operation.
3.  **Legacy Mountpoint:** The `system/live` dataset is critically set to `mountpoint=legacy`. This prevents the ZFS automount service from interfering with the `initrd`'s own logic for mounting the root filesystem. Extensive testing showed this is the most reliable method for booting an ephemeral ZFS root on NixOS.
4.  **Booting:** The `initrd` then proceeds to mount this `zfs:hostname/system/live` filesystem as the new root (`/`), and the system boots into a perfectly clean state.

## Package Management

A core principle of this repository is that all software is managed declaratively. This ensures that every machine's state is reproducible and defined entirely by the code in this repository. Imperative commands to install software are never used.

### Declarative Management: The Single Source of Truth

There are two primary ways packages are managed, depending on their purpose.

#### System-Wide Packages (NixOS Modules)

These are packages that are essential to the machine's function or need to be available to all users. They are typically managed within **Service Profiles** (`modules/nixos/profiles/services/`) for individual applications or **Feature Profiles** (`modules/nixos/profiles/features/`) for broader capabilities.

*   **When to use:**
    *   System services and daemons (e.g., `openssh`, a web server).
    *   Core command-line utilities needed for the machine's role (e.g., `htop`, `curl`, `docker`).
*   **How to define:** Add the package to the `environment.systemPackages` list within a NixOS module, typically a `role` or `profile` located in `modules/nixos/`.

#### User-Specific Packages (Home Manager)

These are packages that are part of a specific user's personal workflow and configuration.

*   **When to use:**
    *   Your personal development tools (e.g., `neovim`, `git`).
    *   Shells, themes, and other user-specific environment items.
    *   Graphical applications used by a desktop user.
*   **How to define:** Add the package to the `home.packages` list within a `home-manager` module, located in `modules/home-manager/`.

### Temporary Packages: `nix shell`

For situations where you need to use a tool temporarily without permanently installing it, the idiomatic command is `nix shell`.

*   **How it works:** Running `nix shell nixpkgs#ripgrep` will start a new shell with the `ripgrep` command available.
*   **Benefit:** Once you `exit` the shell, the tool is gone. This prevents "polluting" your declarative configuration with one-off tools and is perfect for testing or occasional use.

### Anti-Patterns: Avoid Imperative Commands

**Under no circumstances should `nix-env` or `nix profile` be used to install packages on any machine managed by this fleet.**

*   **Commands to Avoid:** `nix-env -iA <package>`, `nix profile install <package>`.
*   **Why it's a bad idea:** These commands modify the system state directly, bypassing our declarative configuration files. This breaks the "single source of truth" principle of the repository. If you use them, the machine's actual state will no longer match the code, and the system is no longer truly reproducible. It is the equivalent of using a configuration management tool like Ansible and then manually installing software with `dnf` or `apt-get`.

## Project Structure

This repository is designed around a modular, scalable, and DRY (Don't Repeat Yourself) philosophy. The structure separates the *definition* of a machine (`hosts`) from the *reusable logic* used to build it (`modules`), keeping the configuration clean and easy to navigate.

```
/
├── flake.nix
├── lib/
│   └── hosts.nix
├── README.md
├── bin/
│   ├── functions/ # Reusable script modules and functions
│   ├── tests/     # Tests for scripts in bin/ and bin/functions/
│   └── ...        # Executable workflow scripts
├── secrets/
│   └── age.key.asc
├── hosts/
│   ├── nixos-01/
│   │   ├── default.nix
│   │   ├── disk.nix
│   │   └── secrets/
│   │       └── machine-id
│   └── common/
│       └── ...
├── modules/
│   ├── nixos/
│   │   ├── roles/
│   │   │   └── common.nix
│   │   ├── profiles/
│   │   │   ├── common/
│   │   │   │   ├── default.nix
│   │   │   │   └── ...
│   │   │   ├── features/
│   │   │   │   └── ...
│   │   │   └── services/
│   │   │       └── ...
│   └── home-manager/
│       └── ...
└── overlays/
    └── default.nix
└── tests/ # Unit/integration tests for deployed Nix configurations
```

### Configuration Philosophy

To keep the configuration organized, we follow a core principle that separates static configuration from dynamic, logic-heavy modules.

*   **`hosts/common/`**: This directory contains collections of **static** base settings that are shared across all hosts. These are simple, direct assignments of values to standard NixOS options (e.g., lists of users, localization settings, base packages). They define *what* the base configuration is.

*   **`modules/`**: This directory is a library of reusable configuration modules. It houses the `roles` and `profiles` (which include `features` and `services`) that define how different aspects of the system are configured. These modules are designed to be self-contained and can range from simple static configurations to complex, dynamic logic.

#### Roles & Profiles Pattern

To ensure configurations are modular, reusable, and easy to understand, this project uses a `roles` and `profiles` pattern with a strict, one-way dependency graph. This allows us to compose a host's final configuration from multiple, small, single-purpose building blocks.

**The Hierarchy:**

1.  **Profiles (`modules/nixos/profiles/`):** These are the smallest building blocks. A profile configures one specific, self-contained aspect of a system. They are further divided into two types:
    *   **Service Profiles (`profiles/services/`):** Configures a single, specific daemon or application (e.g., `ssh.nix`, `nginx.nix`).
    *   **Feature Profiles (`profiles/features/`):** Configures a broader, cross-cutting *capability*. This might involve combining multiple service profiles (e.g., a `lamp-stack` feature) or applying a set of related system settings and policies (e.g., a `security-hardening` feature that sets kernel parameters and installs auditing tools).

2.  **Roles (`modules/nixos/roles/`):** A role defines a high-level identity for a machine. Its only job is to import the specific set of `feature` and `service` profiles required to fulfill that identity.

3.  **Hosts (`hosts/`):** The final host configuration is composed by importing one or **more roles**, and can optionally import individual **feature** or **service** profiles directly to customize its capabilities further. This is the top-level "integrator" that assembles the final machine from the building blocks we've defined.

**Key Principles:**

*   **Multi-Role by Design:** A host can, and often will, have multiple roles assigned to it. This allows for maximum flexibility and composition. For example, a single machine can be both a `dhcp-server` and a `dns-server` by simply importing both roles.
    ```nix
    # In a host's default.nix
    imports = [
      ../../modules/nixos/roles/dhcp-server.nix
      ../../modules/nixos/roles/dns-server.nix
      # ... other profiles
    ];
    ```

*   **Strict One-Way Dependency:** The dependency graph is always `host` -> `role` -> `profile`. A profile should **never** depend on a role or another profile from a different category. This prevents circular dependencies and keeps the logic clean.

*   **Configuration & Overrides:**
    *   Profiles should be self-contained. For example, the `ssh.nix` profile should not only configure the `sshd` service but also declare the firewall ports it needs using mergeable options like `networking.firewall.allowedTCPPorts`.
    *   If a host needs to customize a setting from an imported role or profile, it should do so directly in its own `default.nix`. NixOS's module priority system ensures that the host's specific definition will always win.

*   **The `common` Profile:** A special profile, located in `modules/nixos/profiles/common/`, defines the absolute minimum configuration that every single machine in the fleet must have. Its entrypoint, `default.nix`, imports various modules to establish this foundational configuration. **Every role must import this `common` profile.**

### Directory Purpose

*   **`lib/`**: Contains Nix helper functions that provide automation and simplify the main `flake.nix` file. `lib/hosts.nix` dynamically generates all host configurations.
*   **`bin/`**: Houses executable scripts for managing the fleet. These are operational tools for tasks like deployment, configuration testing, and secret generation.
    *   **`bin/functions/`**: Contains reusable script modules and functions that support the executables in `bin/`. These are not intended to be run directly.
    *   **`bin/tests/`**: Contains scripts designed to test the functionality and quality of the executable scripts in `bin/` and the modules in `bin/functions/`. These are development-time tests (e.g., linting, unit tests for scripts).
*   **`hosts/`**: Contains the specific configuration for each machine in the fleet. Each host has its own directory (e.g., `nixos-01/`) and imports the base configuration from the special `common/` directory. Host-specific secrets, such as the `machine-id`, should be stored within a `secrets/` subdirectory (e.g., `hosts/nixos-01/secrets/machine-id`).
*   **`secrets/`**: Holds encrypted secret files managed by `sops-nix`. This allows secrets to be version-controlled safely.
*   **`overlays/`**: A directory for Nix Overlays, which are used to modify or add packages to the main `nixpkgs` package set. This is for advanced package customization.
*   **`modules/`**: The library of all reusable, dynamic configuration logic.
    *   **`modules/nixos/`**: Contains modules that configure the operating system itself.
    *   **`modules/home-manager/`**: Contains modules for configuring user environments (dotfiles, user-specific packages, etc.).
*   **`tests/`**: Contains unit and integration tests for the deployed Nix configurations and the resulting system state. These are typically run post-deployment or against a running system/VM to verify that the infrastructure is working as intended.

## Usage

### Getting Started: Adding a New Host

To provision a new machine, follow this general workflow:

1.  **Create Host Configuration:** Copy an existing host directory (e.g., `hosts/nixos-01`) to a new directory named after your new host (e.g., `hosts/new-server`).
2.  **Generate Machine ID:** Run `./bin/gen-machine-id new-server` to create a unique, persistent machine ID.
3.  **Configure Host:** Edit the files in `hosts/new-server/`. Because the host's `default.nix` imports the base configuration from `../common/default.nix`, you only need to define settings that are unique to the new machine. Pay special attention to `disk.nix` (to set disk devices and `reservedSpace`) and `default.nix` (to set the hostname and IP address).
4.  **Test the Build:** Before deploying, always run a test build to ensure the configuration is valid: `./bin/test-build new-server`.
5.  **Deploy:** Boot the target machine into the NixOS installer. Once it has an IP address, run the Day-0 deployment script from your control node: `./bin/day0-deploy new-server <ip-address>`.

> **A Note on Persistence:** When configuring new services, remember to choose the correct persistence method. If you use a NixOS option to relocate a service's state files directly into `/persist` (like we do for SSH keys), remember to also use the `mgk.persistence.links` option to create a symbolic link back to the standard path. This will ensure system-wide compatibility.

### Workflow Scripts

The `bin/` directory contains several scripts to simplify common tasks:

*   **`day0-deploy`**: Deploys a NixOS configuration to a new machine. This is a destructive operation that will wipe the target's disks.
    *   *Syntax:* `./bin/day0-deploy <hostname> <ip-address>`
*   **`explore-config`**: Lets you inspect the final, evaluated NixOS configuration for a given host.
    *   *Syntax:* `./bin/explore-config <hostname> [option_path]`
*   **`gen-machine-id`**: Generates and saves a new machine-id for a host.
    *   *Syntax:* `./bin/gen-machine-id <hostname>`
*   **`test-build`**: Builds the NixOS configuration for a host locally without deploying it. This is essential for validating changes.
    *   *Syntax:* `./bin/test-build <hostname>`
*   **`vm-nixos-01.sh`**: A helper script to create and destroy the `nixos-01` VirtualBox VM used for testing.
    *   *Syntax:* `./bin/vm-nixos-01.sh [--create|--destroy]`
*   **`vm-nix-cache.sh`**: A helper script to create and destroy the `nix-cache` VirtualBox VM used for the binary cache server.
    *   *Syntax:* `./bin/vm-nix-cache.sh [--create|--destroy]`

## Roadmap

- **Enforce `VMSVGA` Graphics Controller for VirtualBox VMs:** Our testing has proven that the NixOS VirtualBox guest additions are optimized for the modern `VMSVGA` graphics controller. Using legacy controllers like `VBoxVGA` or `VBoxSVGA` causes the `vboxvideo` driver to fail, resulting in a frozen console on boot. All VM creation scripts and documentation should enforce the use of `VMSVGA`.

- **Silence `systemd-resolved` Activation Warnings:** During boot, logs show `Activation via systemd failed for unit 'dbus-org.freedesktop.resolve1.service': Unit not found.`. This is a cosmetic warning that occurs because a component is trying to contact `systemd-resolved` via D-Bus, but we use `resolvconf` with NetworkManager for DNS. This should be investigated to silence the unnecessary warning.

- **Investigate `EFI loader partition unknown` Message:** The `systemd-gpt-auto-generator` logs that it cannot find the `LoaderDevicePartUUID` EFI variable. While this is harmless in our ZFS-based boot setup (as the system correctly finds its root partition), we should explore if this variable can be set via the bootloader to achieve a perfectly clean boot log.

This section outlines future goals and advanced features to be implemented in MGK Fleet.

### Implement Local Binary Cache

To solve for slow deployment times caused by re-downloading packages, a local binary cache will be implemented using `attic`. This is a high-priority quest broken into several stages:
1.  Deploy a basic, functional `attic` server.
2.  Configure clients to use the cache and verify functionality.
3.  Develop a workflow to populate the cache.
4.  (Future) Enhance the backend with PostgreSQL and S3 storage.

More details on this quest can be found in the `QUEST-BINARY-CACHE.md` document.

### Day-N Fleet Management (`deploy-rs`)

While `nixos-anywhere` handles the initial install, ongoing "Day N" management will be handled by `deploy-rs`. A `deploy.sh` script will be created to provide a high-level interface to `deploy-rs`, enabling features like:
*   **Tag-Based Deployments:** Using `nix eval` and `jq` to filter hosts based on metadata, allowing for targeted updates (e.g., deploy to all web servers).
*   **Granular Profile Updates:** Deploying user-level applications without requiring a full system rebuild.
*   **Automatic Rollbacks:** Using `deploy-rs`'s health check feature to automatically roll back a machine if an update fails.

### Secrets Management & Workflow Scripts

To enhance the security and usability of secrets management with `sops-nix`, a full workflow will be implemented. This quest involves several sub-goals:

*   **Pre-generation of SSH Keys (Sub-quest):** A new script, `bin/gen-ssh-host-keys.sh`, will be created to pre-generate persistent SSH host keys for a given host, storing them in its secrets directory. This aligns with our principle of pre-generating secrets before deployment.

*   **Secure Attic Keys:** The JWT secret and public key for the `attic` cache server will be securely managed, likely via `sops-nix`.

*   **`encrypt-fleet` (Secrets Linter):** This script will act as a critical pre-commit or pre-push safety check. Instead of just encrypting files, its primary role is to validate the repository's security posture. It will read a manifest of all files that are supposed to be encrypted and verify that they are, warning the user if any are in a plaintext state. It will also scan for sensitive unencrypted files that should not be committed (like the raw `age.key`) and ensure the `.gitignore` file is correctly configured to protect secrets. This provides a powerful safety net against accidentally exposing sensitive data.

*   **`decrypt-fleet` (Bulk Decryption):** While individual files can be easily edited via `sops <filename>`, this script will provide a simple command to decrypt all secret files at once into their plaintext versions. This is a convenience utility for situations where a user might need to work with multiple unencrypted files simultaneously for inspection or other ad-hoc tasks.

### Comprehensive Health Checking System

A suite of health checks will be developed to create a robust, automated testing framework. The primary goal is to verify that a freshly deployed system's actual state perfectly matches the intent of its declarative configuration. This system will be crucial for ensuring that changes to the NixOS modules have the desired effect and don't cause regressions. The ultimate vision is a fully automated test pipeline: create a new VM, perform a Day-0 deployment, and then execute the health check suite against the new machine.

Potential checks would include:

*   **Filesystem & Persistence Checks:**
    *   Verify that the `zfs list` output exactly matches the declarative dataset layout.
    *   Confirm that all persistence bind mounts are active (e.g., `/var/log` is correctly mounted to `/persist/var/log`).
    *   Check that the ephemeral root filesystem (`/`) is a ZFS clone originating from the correct snapshot.
    *   Scan the filesystem for any dangling symbolic links.
    *   Validate that permissions and ownership on critical persistent directories (like user homes) are correct.

*   **Convention Checks:**
    *   Verify that for every host, its directory name under `hosts/` matches the `networking.hostname` value set in its configuration.

*   **Networking Checks:**
    *   Confirm the host has the correct static IP address, subnet, and gateway.
    *   Test basic network connectivity by pinging the gateway and resolving external DNS names.

*   **Service & Security Checks:**
    *   Verify that all enabled `systemd` services are active and running without errors.
    *   Confirm that key services like `sshd` are listening on their specified custom ports.
    *   Once implemented, check that secrets were deployed correctly and are accessible to their services.

### Create Host Template

To streamline the process of adding new hosts, a `hosts/template-host` directory will be created. This will serve as a golden template that can be copied to start a new host configuration. The workflow scripts (`day0-deploy`, `test-build`, etc.) will be updated to ignore this template directory when listing available hosts.

### Project Portability & Central Configuration

To make the project usable by other people and encourage contributions, a future goal is to abstract away all hardcoded, user-specific values. This will be achieved by creating a central configuration file (e.g., `config.nix`). This file will allow a user to define key variables in one place, which are then referenced throughout the rest of the configuration.

Examples of values to be managed here include:
*   Primary username (e.g., `ld`) and user details.
*   The URL for the local Nix cache substituter.
*   Hostnames and IP addresses, separating the definition from the implementation.

### Firewall Configuration

A firewall will be implemented on all hosts to enforce a security policy. The chosen tool is `firewalld` to provide a familiar interface (`firewall-cmd`). The initial firewall configuration will need to account for ports already in use by the project:
*   **All Hosts:** Allow incoming traffic on TCP port `42042` for SSH.
*   **`nix-cache` Host:** Allow incoming traffic on TCP port `8080` for the `attic` cache server.

### Refactor SSH Service Module

The `ssh.nix` profile will be refactored and moved to `modules/nixos/profiles/services/ssh-server.nix`. This aligns with the `Roles & Profiles Pattern` by explicitly defining it as a service and placing it in the correct directory. References to `ssh.nix` in the documentation will also be updated to `ssh-server.nix` during this refactoring step. **Crucially, `base.nix` will need to be updated to import the SSH service module from its new location.**

### Package Management Strategy

Develop a comprehensive strategy for package management across the fleet. This will involve clarifying the roles of different configuration locations for packages, such as `hosts/common/pkgs-base.nix`, `modules/nixos/profiles/base/packages.nix`, and Home Manager. The goal is to minimize the number of places where packages are defined, ensure consistency, and clearly distinguish between system-wide tools, base system packages, and user-specific workflow tools (e.g., `vim` vs. `git`).

### Automatic Rollback Canary Service

For an even higher level of resilience, a future goal is to implement a "canary" workflow that allows a machine to automatically heal itself from a bad update that only manifests after a reboot. This is designed to solve the problem of post-reboot health checks, extending the automatic rollback capabilities inspired by `deploy-rs`.

The proposed architecture is:

1.  **Canary Service:** A custom `systemd` service (e.g., `generation-verifier.service`) will be created as part of the NixOS configuration.
2.  **One-Shot Execution:** This service will be configured to run only once, on the very first boot of a new system generation.
3.  **Local Health Checks:** The service's primary job is to execute a script that performs critical health checks on the local machine (e.g., "is the main application responding?", "is networking fully functional?").
4.  **Success ("Blessing" the Generation):** If all health checks pass, the service completes successfully and disables itself, effectively "blessing" the current generation as known-good.
5.  **Failure (Automatic Rollback):** If any health check fails, the service will execute a final command: `nixos-rebuild switch --rollback && reboot`. This will cause the system to automatically revert to its last known-good generation and reboot, healing itself without any manual intervention.

### Impermanence Handling Tooling

A future goal is to develop a suite of custom scripts to streamline the management of the impermanent filesystem.

*   **Discovery Tool**: A script to help identify data that should be persisted. This tool would scan the filesystem for changes after an application is used and cross-reference those changes against the list of known persistent mountpoints. It would then report any new, non-persistent data paths that might be candidates for persistence.
*   **Migration Assistant Tool**: An interactive script to automate the "Imperative Data Migration" procedure. For a given path (e.g., `/opt/my-app`), the tool would:
    1.  Generate the required Nix code to add the new dataset to the correct `disk.nix` file.
    2.  Offer to automatically perform the `mv`, `deploy`, and `mv back` steps in a controlled sequence.
    3.  Include a dry-run mode to show what actions would be taken without executing them.
    4.  Potentially integrate with Git to automatically create a new branch for the configuration change.

### Ephemeral Home Directory

This is an advanced evolution of the impermanence model. The goal is to apply the ephemeral pattern to user home directories, preventing the accumulation of unwanted cache files and application "cruft."

**Design:**

Instead of mounting `<hostname>/persist/home/ld` as a single persistent home directory, it would become a non-mounted container for more granular datasets. Each piece of data to be kept is given its own dataset and mountpoint.

*   `.../user/home/ld/documents` -> mounted at `/home/ld/Documents`
*   `.../user/home/ld/projects` -> mounted at `/home/ld/Projects`
*   `.../user/home/ld/ssh_config` -> mounted at `/home/ld/.ssh`

The `/home/ld` directory itself would be ephemeral. Any file not explicitly placed on a persistent dataset would be wiped away on reboot.

**Warnings and Phased Approach:**

This pattern requires significant discipline and has a high risk of accidental data loss. The default behavior for any new file becomes "delete on reboot." Therefore, this should be implemented as a future phase, *after* the base system is stable and well-understood. The initial implementation will use a fully persistent home directory for safety and ease of use.

### MAC-based Network Configuration

To improve the robustness of the network configuration, a future goal is to define NetworkManager profiles based on an interface's MAC address rather than its kernel-assigned name (e.g., `enp7s0`). This ensures that the correct network configuration is applied even if the interface name changes between boots or hardware revisions.
