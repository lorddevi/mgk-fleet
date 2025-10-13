# Quest: Local Nix Binary Cache

This document outlines the plan, design decisions, and implementation steps for creating a local Nix binary cache to accelerate development and deployment within the `mgk-fleet` project.

## 1. The Goal & The Problem

**The Problem:** Day-0 deployments and repeated test builds are slow due to the need to constantly re-download Nix packages from the official `cache.nixos.org` over the internet.

**The Goal:** To create a local, self-hosted binary cache on the LAN. All hosts in the fleet will be configured to query this local cache first before falling back to the official cache. This will dramatically speed up deployments by serving packages from a fast, local source.

## 2. The Chosen Technology: `attic`

After consideration, we have chosen `attic` as the caching server software. While it does not provide the "pull-through" caching we initially sought, it is a modern, robust, and feature-rich server with a clear path for future enhancements.

**Key Realization:** The cache must be **explicitly populated**. It will not automatically download packages that clients request. Our workflow must account for this.

## 3. Architectural Design & Principles

This feature will be implemented following the project's established architectural principles.

### Staged Implementation

To manage complexity, the implementation is broken into four stages:

*   **Stage 1 (This Quest):** Deploy a basic, functional `attic` server on the new `nix-cache` host using the default SQLite database and local filesystem storage.
*   **Stage 2 (This Quest):** Configure client hosts to use the new cache and verify that it is working correctly.
*   **Stage 3 (Future Quest):** Develop a workflow and scripts (`populate-binary-cache.sh`) to easily and automatically populate the cache with required packages.
*   **Stage 4 (Future Quest):** Enhance the `attic` server by migrating its backend to PostgreSQL and its storage to a self-hosted S3-compatible service like MinIO.

### Declarative, Pre-Generated Secrets

To maintain a fully declarative and reproducible infrastructure, all necessary secrets will be pre-generated before deployment. This avoids manual post-install steps and solves the bootstrapping dilemma.

*   **JWT Secret:** A new script, `bin/gen-attic-jwt.sh`, will be created. It will use `openssl` to generate a secret and save it to `secrets/attic-jwt.secret`. The `attic-server.nix` module will read this file directly.
*   **Cache Public Key:** The server's public key can only be known *after* it runs for the first time. To solve this, a second script, `bin/fetch-attic-key.sh`, will be created. This script will be run **once** after the initial deployment of `nix-cache`. It will SSH into the server, use the `attic` client CLI to retrieve the public key, and save it to `secrets/attic-public.key`.

### "Smart" Client Configuration

The client-side configuration will be designed to be robust and automatic.

*   A new common module, `hosts/common/attic-client.nix`, will contain all client-side logic.
*   It will use `builtins.pathExists` to check for the existence of `secrets/attic-public.key`.
*   The local cache will only be enabled for hosts if the `attic-public.key` file exists **and** a new master toggle (`mgk.cache.enable`) is set to `true` in the host's configuration. This provides both automatic enablement after the initial setup and manual override capability.

### Roles & Profiles Pattern

The new server will be configured using our established pattern:

*   **Service Profile:** A new `modules/nixos/profiles/services/attic-server.nix` will be created to encapsulate the configuration of the `atticd` daemon.
*   **Role:** A new `modules/nixos/roles/nix-cache.nix` will be created. Its purpose is to define the "Binary Cache Server" identity by importing the `attic-server.nix` profile and the `base.nix` profile.
*   **Host:** The new `hosts/nix-cache/default.nix` will import the `nix-cache` role.

## 4. Implementation Plan (Stage 1 & 2)

This is the step-by-step plan to achieve a functional basic cache and connect clients to it.

1.  **Update `README.md`:** Add this quest and its related roadmap items to the main project `README.md`.

2.  **Prepare Dev Environment:**
    *   Add the `attic` client and `openssl` packages to the `devShell` in `flake.nix` to make the necessary tools available.

3.  **Create Key Generation Scripts:**
    *   Create `bin/gen-attic-jwt.sh` to generate the JWT secret and save it to `secrets/attic-jwt.secret`.
    *   Create `bin/fetch-attic-key.sh` to SSH into the deployed server, run `attic cache info default`, and save the public key to `secrets/attic-public.key`.

4.  **Create Server Configuration:**
    *   Create the `modules/nixos/profiles/services/attic-server.nix` module. It will read the JWT secret from `secrets/attic-jwt.secret`.
    *   Create the `modules/nixos/roles/nix-cache.nix` role that imports the `attic-server` and `base` profiles.
    *   Create the new `hosts/nix-cache` host configuration, which uses the new role and has the `attic` client package installed.

5.  **Create Client Configuration:**
    *   Create `hosts/common/attic-client.nix`. This module will contain the "smart" logic to only enable the cache if `mgk.cache.enable` is true and `secrets/attic-public.key` exists.

6.  **Execute and Bootstrap:**
    *   The user will run `gen-attic-keys.sh`.
    *   The user will use the existing `bin/vm-nix-cache.sh` script to create the VM.
    *   The user will deploy the `nix-cache` VM for the first time.
    *   The user will run `fetch-attic-key.sh` to retrieve and save the public key.

7.  **Final Verification:**
    *   The user will re-deploy `nixos-01` with `mgk.cache.enable = true;` set. This deployment should be significantly faster, proving the cache is working as intended.

8.  **Document New Scripts:** Add entries for `bin/gen-attic-jwt.sh` and `bin/fetch-attic-key.sh` to the "Workflow Scripts" section of the main `README.md`.

## 5. References

This section contains a list of URLs with official documentation and community resources related to `attic`. These can be used to restore context on the tool's features and intended usage.

*   **Introduction:** [https://docs.attic.rs/introduction.html](https://docs.attic.rs/introduction.html) - High-level overview of Attic's goals and features.
*   **Tutorial:** [https://docs.attic.rs/tutorial.html](https://docs.attic.rs/tutorial.html) - A basic tutorial covering the main workflow.
*   **NixOS Deployment Guide:** [https://docs.attic.rs/admin-guide/deployment/nixos.html](https://docs.attic.rs/admin-guide/deployment/nixos.html) - Specific instructions for deploying `atticd` on a NixOS server.
*   **User Guide:** [https://docs.attic.rs/user-guide/index.html](https://docs.attic.rs/user-guide/index.html) - Instructions on how to use the `attic` client to interact with a server.
*   **`atticd` CLI Reference:** [https://docs.attic.rs/reference/atticd-cli.html](https://docs.attic.rs/reference/atticd-cli.html) - Help page for the server daemon binary.
*   **`atticadm` CLI Reference:** [https://docs.attic.rs/reference/atticadm-cli.html](https://docs.attic.rs/reference/atticadm-cli.html) - Help page for the server administration tool.
*   **`attic` CLI Reference:** [https://docs.attic.rs/reference/attic-cli.html](https://docs.attic.rs/reference/attic-cli.html) - Help page for the client binary.
*   **Discourse Announcement:** [https://discourse.nixos.org/t/introducing-attic-a-self-hostable-nix-binary-cache-server/24343](https://discourse.nixos.org/t/introducing-attic-a-self-hostable-nix-binary-cache-server/24343) - The original announcement post by the developer, showing example workflows.
*   **Configuration Template:** [https://raw.githubusercontent.com/zhaofengli/attic/refs/heads/main/server/src/config-template.toml](https://raw.githubusercontent.com/zhaofengli/attic/refs/heads/main/server/src/config-template.toml) - The complete TOML configuration template, showing all available server options.
*   **NixOS Options:** [https://search.nixos.org/options?channel=25.05&show=services.atticd.settings&query=attic](https://search.nixos.org/options?channel=25.05&show=services.atticd.settings&query=attic) - The official search page for the `services.atticd.settings` NixOS options.
