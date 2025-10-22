# Quest: Local Nix Binary Cache

This document records the plan, design decisions, and implementation steps for creating a local Nix binary cache within the `mgk-fleet` project.

## 1. The Goal & The Problem

**The Problem:** Day-0 deployments and repeated test builds are slow due to the need to constantly re-download Nix packages from the official `cache.nixos.org` over the internet.

**The Goal:** To create a local, self-hosted binary cache on the LAN. All hosts in the fleet will be configured to query this local cache first, dramatically speeding up deployments.

## 2. The Chosen Technology: `attic`

We have chosen `attic` as the caching server software. It is a modern, robust, and feature-rich server. The cache must be **explicitly populated**; it does not act as a pull-through cache.

## 3. Staged Implementation

*   **Stage 1 [COMPLETED]:** Deploy a basic, functional `attic` server on the `nix-cache` host, including full, zero-touch automation of the initial server setup.
*   **Stage 2 [COMPLETED]:** Configure all client hosts to use the new cache as a public substituter.
*   **Stage 2.5 (Next):** Declaratively provide administrators (`root` and `ld`) with an admin token to allow them to push to the cache from any machine.
*   **Stage 3 (Future Quest):** Develop a workflow and scripts to automatically populate the cache.
*   **Stage 4 (Future Quest):** Enhance the `attic` server by migrating its backend to PostgreSQL and its storage to a self-hosted S3-compatible service like MinIO.

## 4. Architectural Deep Dive & Key Discoveries

The journey to a fully automated and functional cache revealed several critical insights that now form the core of our design.

### The Great Hash Mismatch & The `flake.lock`

The most profound challenge was discovering that different machines were attempting to build packages with different hashes. This occurred because the flake's inputs (especially `nixpkgs`) were not locked. One machine would build a package from a slightly newer version of `nixpkgs` than another, leading to a different hash. When a client requested hash `B`, our cache, which only contained hash `A`, could not serve it.

**Solution:** The `flake.lock` file. By creating and committing a `flake.lock` file, we guarantee that every build, on every machine, for every part of this project, uses the exact same versions of all dependencies. This ensures that store path hashes are identical and reproducible across the fleet, which is the fundamental requirement for a binary cache to function.

### The `nixos-anywhere` Environment

We discovered that the `nixos-anywhere` deployment tool operates in a highly isolated environment. Configuring the Nix daemon on the control node (`Angband`) was not sufficient, as `nixos-anywhere`'s internal calls to `nix build` and `nix copy` did not inherit these settings. 

**Solution:** The `--no-substitute-on-destination` flag. By adding this flag to the `nixos-anywhere` command in our `day0-deploy` script, we forced all substitution to happen on the control node (`Angband`), which has a fully populated local `/nix/store` that acts as a passive cache, dramatically speeding up the initial deployment.

### Build-time File Dependencies

The build for our client configuration initially failed because it could not find the public key file. This revealed that for a file to be available during a Nix build, it must be tracked by `git`.

**Solution:** We added the `secrets/` directory to the `git` index and created a commit. This ensures the `secrets/attic/nix-cache_master.pub` file is copied to the Nix store as part of the flake's source, making it available to `builtins.readFile`.

### Server-Side Race Conditions & Automation

Automating the `atticd` server required solving several challenges:

*   **Race Condition:** The `atticd` service needed time to perform database migrations on first boot. Our bootstrap script was too fast and would fail. The solution was to have the script tactically `systemctl restart atticd.service` to force it into a known-good state.
*   **Packaging & Dependencies:** The bootstrap script was packaged using `writeShellApplication` to provide it with all its command-line dependencies (`curl`, `attic`, etc.) in the minimal `systemd` environment.
*   **`systemd` Quirks:** We had to solve several other `systemd` issues, including waiting for ZFS mounts (`wants=zfs-mount.service`) and providing a `$HOME` directory for the `attic login` command (`Environment="HOME=/root"`).

## 5. Progress Log

*   **[COMPLETED]** Stage 1: Fully automated `attic-server` deployment.
*   **[COMPLETED]** Created `bin/attic-fetch-client-keys` script to retrieve secrets.
*   **[COMPLETED]** Created `attic-client.nix` feature profile to configure hosts as public substituters.
*   **[COMPLETED]** Solved build and deployment issues related to `flake.lock`, `nixos-anywhere`, and build-time file access.
*   **[COMPLETED]** Stage 2: All clients are now successfully configured to use the cache.

## 6. Next Steps: Stage 2.5 - Declarative Admin Access

Our current victory is that all hosts can *read* from the cache. The final step is to grant certain users the ability to *write* to it from any machine.

**The Goal:** Declaratively manage the `~/.config/attic/config.toml` file for both the `root` and `ld` users across the entire fleet using Home Manager.

**The Plan:**

1.  **Create a Common Home Manager Module:** We will create a new, reusable Home Manager module at `modules/home-manager/common/attic-admin.nix`.
2.  **Declarative `config.toml`:** This module will be responsible for generating the `config.toml` file. The `token` field will be populated from a secret file.
3.  **Secret Management with `sops-nix`:** The admin token is a secret. The module will use `sops-nix` to securely access the token from the encrypted file at `secrets/attic/nix-cache_master_ld.token`.
4.  **Import the Common Module:** Both the `ld` user's configuration (`modules/home-manager/ld/default.nix`) and the `root` user's configuration (`modules/home-manager/root/default.nix`) will be modified to import this new common module.

This will create a DRY, secure, and declarative method for managing administrator access to the cache, completing the final stage of this quest.
