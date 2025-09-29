# MGK Fleet

## Overview

`mgk-fleet` is the central source of truth for declaratively managing all NixOS installations, from bare-metal servers to virtual machines. It is a Git repository built around the Nix Flakes ecosystem to ensure reproducible, testable, and automated deployments.

The name is a combination of "MGK," a personal project brand, and "Fleet," referring to the collection of machines this repository will control.

## Core Goals

*   **Declarative Management:** Every aspect of a machine's configuration, from disk partitioning to installed software, will be defined as code in this repository.
*   **Automated Installation (Day 0):** Provide a robust, repeatable system for installing NixOS on new hardware from scratch.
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

For the initial "Day 0" installation, `nixos-anywhere` is used. It is a one-time command run from a controller that connects to a target machine running the NixOS installer, wipes the disks, applies the `disko` layout, and installs the OS as defined in our flake.

### `deploy-rs`

For ongoing "Day N" management, `deploy-rs` was chosen as the fleet deployment tool. While other tools like Colmena exist, `deploy-rs` was selected for two compelling, "killer" features:

1.  **Granular Profiles:** `deploy-rs` allows for the deployment of software to a machine *without* requiring a full system rebuild. This means we can update a specific user-level application or service without creating a new OS generation, offering a faster, safer, and more granular update process.
2.  **Automatic Rollbacks:** It has a built-in health check mechanism. If a deployment fails a post-update check (e.g., a web service doesn't respond), `deploy-rs` can automatically roll the machine back to its last known-good configuration, providing a critical safety net against bad deployments.

#### Tag-Based Deployments

To replicate the powerful tag-based targeting found in tools like Ansible or Colmena, this project will use a combination of `nix eval` and `jq` to filter hosts based on custom metadata defined in the `flake.nix` file. This allows for flexible deployments to subsets of the fleet (e.g., `role = "webserver"`) while still using `deploy-rs`.

## Package Management

A core principle of this repository is that all software is managed declaratively. This ensures that every machine's state is reproducible and defined entirely by the code in this repository. Imperative commands to install software are never used.

### Declarative Management: The Single Source of Truth

There are two primary ways packages are managed, depending on their purpose.

#### System-Wide Packages (NixOS Modules)

These are packages that are essential to the machine's function or need to be available to all users.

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

## ZFS Layout

This project uses a specific ZFS layout to enable impermanence and provide clear separation between system and user data. The layout is defined declaratively in each host's `disk.nix` file.

```
<hostname>/
├── local/
│   ├── nix
│   └── var/
│       ├── log
│       └── lib
├── persist/
│   ├── home/
│   │   ├── root
│   │   └── ld
│   └── safe         (mountpoint: /safe)
└── system/
    ├── blank
    └── root
```

*   **`<hostname>/`**: The root pool is named after the machine's hostname (e.g., `orthanc`).
*   **`local/`**: Contains data that must persist but is specific to the machine's state. `local/nix` is the most critical, as it contains the Nix Store where all software lives.
*   **`persist/`**: Contains valuable user data that should be snapshotted and backed up. This includes user home directories and a dedicated staging area for data migrations.
    *   `persist/safe`: Mounted at `/safe`, this dataset's sole purpose is to be a temporary holding area when performing an "Imperative Data Migration" (see below).
*   **`system/`**: Contains the operating system itself and is the key to the impermanence feature.

### Naming Conventions

*   **Pools**: The primary pool for a system is named after its hostname (e.g., `orthanc`). Additional storage pools should be named `hostname-purpose` (e.g., `orthanc-stor`).
*   **Datasets**: To maintain clarity, dataset paths should mirror the filesystem paths they represent. To persist `/opt/my-app`, the corresponding dataset would be `<hostname>/persist/opt/my-app`. This may involve creating intermediate, non-mountable datasets (like `<hostname>/persist/opt`) to keep the hierarchy clean.

### Impermanence

The impermanence (or ephemeral root) feature is achieved via a ZFS clone mechanism:

1.  **Golden Image**: On initial setup, NixOS is installed into the `<hostname>/system/blank` dataset. A ZFS snapshot (e.g., `@pristine`) is immediately taken of this dataset.
2.  **Boot Process**: On every boot, a script destroys the old `<hostname>/system/root` dataset and creates a new, perfectly clean one by cloning the `@pristine` snapshot. This is an instantaneous operation.
3.  **Booting Future Generations**: The cloned `root` filesystem contains the directory structure needed to boot, but the actual OS generation is determined by the `/nix/var/nix/profiles/system` symlink, which lives on the persistent `<hostname>/local/nix` dataset. This allows the system to boot new generations while still resetting the root filesystem to a clean state every time.

#### Imperative Data Migration

When an existing path on the ephemeral root needs to be made persistent, a manual, one-time data migration is required. The declarative system will create the new persistent storage, but it will not automatically move the data that was previously at that location.

**Procedure:**

1.  **SSH into the target machine.**
2.  **Move the data:** Move the target directory to the dedicated `/safe` staging area (e.g., `sudo mv /opt/my-app /safe/my-app-temp`).
3.  **Update configuration:** On your control node, edit the host's `disk.nix` file to define the new persistent dataset.
4.  **Deploy:** Run `deploy .#hostname` to apply the change. NixOS will create the new, empty, persistent dataset on the target machine.
5.  **Move data back:** SSH back into the target machine and move the data from the staging area into its new, permanent home (e.g., `sudo mv /safe/my-app-temp/* /opt/my-app/`).
6.  **Verify:** Clean up the temporary directory from `/safe` and check that file ownership and permissions are correct.

### Gotchas and Warnings

*   **The Ephemeral Root Has No Space**: Because the root filesystem is a temporary clone, it has no meaningful free space of its own. Do not write large files to paths like `/tmp` or `/root` unless you have explicitly made them persistent. Always place large files on a persistent dataset (e.g., within `/home/ld`).
*   **Mind the Mounts**: Be careful when creating new persistent datasets. Ensure you are not unintentionally hiding or overriding a directory that is part of the standard NixOS system and is meant to be ephemeral.

## Project Structure

This repository is designed around a modular, scalable, and DRY (Don't Repeat Yourself) philosophy. The structure separates the *definition* of a machine (`hosts`) from the *reusable logic* used to build it (`modules`), keeping the configuration clean and easy to navigate.

```
/
├── flake.nix
├── README.md
├── bin/
│   └── deploy.sh
├── secrets/
│   ├── secrets.yaml
│   └── .sops.yaml
├── hosts/
│   ├── web-server-01/
│   │   ├── default.nix
│   │   └── disk.nix
│   └── common.nix
├── modules/
│   ├── nixos/
│   │   ├── roles/
│   │   │   └── web-server.nix
│   │   └── profiles/
│   │       └── base.nix
│   └── home-manager/
│       ├── common/
│       │   └── bash.nix
│       ├── ld/
│       │   ├── default.nix
│       │   └── git.nix
│       └── root/
│           └── default.nix
└── overlays/
    └── default.nix
```

### Directory Purpose

*   **`bin/`**: Houses executable scripts for managing the fleet, such as the `deploy.sh` script for tag-based deployments.
*   **`hosts/`**: Contains the specific configuration for each machine in the fleet. Each host's `default.nix` is its entrypoint, where it imports the necessary modules, roles, and profiles to define its unique state.
*   **`secrets/`**: Holds encrypted secret files managed by `sops-nix`. This allows secrets to be version-controlled safely.
*   **`overlays/`**: A directory for Nix Overlays, which are used to modify or add packages to the main `nixpkgs` package set. This is for advanced package customization.
*   **`modules/`**: The library of all reusable configuration logic. This is the heart of the repository's modularity.
    *   **`modules/nixos/`**: Contains modules that configure the operating system itself.
        *   `roles/`: Defines major functions for a machine (e.g., `web-server.nix`). A host "is" a role.
        *   `profiles/`: Defines smaller, cross-cutting feature sets (e.g., `development-tools.nix`). A host "has" a profile.
    *   **`modules/home-manager/`**: Contains modules for configuring user environments (dotfiles, user-specific packages, etc.).
        *   `common/`: This is key to a DRY configuration. It holds settings shared between multiple users (e.g., a common `bash.nix`).
        *   `ld/`, `root/`: These directories contain configurations specific to each user. They will typically import modules from `common/` and add their own unique settings on top, leveraging Nix's **deep merging** to combine the configurations automatically.

### Expansion and Future Usage

This structure is designed to grow without becoming chaotic. Adding new, complex configurations like a personal Emacs setup is straightforward.

**Example: Adding a Shared Emacs Configuration**

Let's say you want to create a shared Emacs configuration for both `ld` and `root`, but with `ld` having some extra keybindings.

1.  **Create the Module Directory**: You would create a new directory: `modules/home-manager/common/emacs/`.
2.  **Break Down the Configuration**: Inside this new directory, you can create as many files as you need to keep the configuration manageable, avoiding monolithic files:
    *   `ui.nix`
    *   `org-mode.nix`
    *   `programming.nix`
3.  **Assemble with Imports**: A `default.nix` inside the `emacs/` directory would assemble these pieces using `imports = [ ./ui.nix ./org-mode.nix ./programming.nix ];`.
4.  **Apply and Override**:
    *   The main `modules/home-manager/common/default.nix` would then import `./emacs/default.nix`.
    *   The `ld`-specific configuration could then import a file like `modules/home-manager/ld/emacs-overrides.nix` to add extra keybindings. Thanks to deep merging, these settings will be cleanly combined.

This same pattern applies to any new role, profile, or complex user-level application. The structure provides a clear place to put the new logic and a standard mechanism (`imports`) for applying it.

## Usage
### Building the Configurations
To build the configurations, and test them out, this command needs to be ran (Replace the hostname in the middle of the command with the hostname you desire to build:

```
nix build .#nixosConfigurations.nixos-01.config.system.build.toplevel
```

## Roadmap

This section outlines future goals and advanced features to be implemented in MGK Fleet.

### Self-Healing Canary Generation Rollback

For an even higher level of resilience, a future goal is to implement a "canary" workflow that allows a machine to automatically heal itself from a bad update that only manifests after a reboot. This is designed to solve the problem of post-reboot health checks.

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

*   `.../persist/home/ld/documents` -> mounted at `/home/ld/Documents`
*   `.../persist/home/ld/projects` -> mounted at `/home/ld/Projects`
*   `.../persist/home/ld/ssh_config` -> mounted at `/home/ld/.ssh`

The `/home/ld` directory itself would be ephemeral. Any file not explicitly placed on a persistent dataset would be wiped away on reboot.

**Warnings and Phased Approach:**

This pattern requires significant discipline and has a high risk of accidental data loss. The default behavior for any new file becomes "delete on reboot." Therefore, this should be implemented as a future phase, *after* the base system is stable and well-understood. The initial implementation will use a fully persistent home directory for safety and ease of use.

### MAC-based Network Configuration

To improve the robustness of the network configuration, a future goal is to define NetworkManager profiles based on an interface's MAC address rather than its kernel-assigned name (e.g., `enp7s0`). This ensures that the correct network configuration is applied even if the interface name changes between boots or hardware revisions.

### Secrets Management Workflow Scripts

To enhance the security and usability of secrets management with `sops-nix`, two helper scripts will be developed.

*   **`encrypt-fleet` (Secrets Linter):** This script will act as a critical pre-commit or pre-push safety check. Instead of just encrypting files, its primary role is to validate the repository's security posture. It will read a manifest of all files that are supposed to be encrypted and verify that they are, warning the user if any are in a plaintext state. It will also scan for sensitive unencrypted files that should not be committed (like the raw `age.key`) and ensure the `.gitignore` file is correctly configured to protect secrets. This provides a powerful safety net against accidentally exposing sensitive data.

*   **`decrypt-fleet` (Bulk Decryption):** While individual files can be easily edited via `sops <filename>`, this script will provide a simple command to decrypt all secret files at once into their plaintext versions. This is a convenience utility for situations where a user might need to work with multiple unencrypted files simultaneously for inspection or other ad-hoc tasks.

### Declarative State Linking

To improve compatibility with applications that expect files to exist in standard filesystem locations, a mechanism will be created to declaratively link state from the `/persist` directory back to the ephemeral root filesystem.

**Problem:** The current persistence model correctly stores state (like SSH host keys in `/persist/etc/ssh`) and configures the primary service (the SSH daemon) to find it there. However, other applications or scripts that are unaware of this custom layout will fail if they look for the keys in the standard `/etc/ssh` directory.

**Solution:** The `persistence.nix` module will be enhanced to accept a new option, likely a list of file paths. For each path in the list, the module will automatically create a symbolic link from the file's standard location on the root filesystem to its actual location under `/persist`.

**Example Implementation:**
1.  A new option, `services.mgk.persistence.links`, would be created.
2.  In `common.nix`, this list would be populated:
    ```nix
    services.mgk.persistence.links = [
      "/etc/ssh/ssh_host_ed25519_key"
      "/etc/ssh/ssh_host_rsa_key"
    ];
    ```
3.  The `persistence.nix` module would then generate the necessary `ln -s /persist/etc/ssh/ssh_host_ed25519_key /etc/ssh/ssh_host_ed25519_key` command or equivalent NixOS configuration, ensuring the links are always present.
