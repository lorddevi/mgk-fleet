# Project Context & Resumption Brief for mgk-fleet

Hello. We are resuming a session working on the `mgk-fleet` project. This file contains the necessary context and instructions for you to get up to speed quickly.

## 1. Project Overview

`mgk-fleet` is a sophisticated, centralized NixOS configuration management project. Its purpose is to declaratively manage a fleet of machines (servers, workstations, VMs) from a single Git repository.

The architecture is built on modern Nix ecosystem tools and features several advanced concepts:
*   **Nix Flakes:** The project is flake-based, with `flake.nix` as the entry point.
*   **Ephemeral Root Filesystem:** All hosts use an ephemeral root filesystem based on a "golden image" ZFS snapshot. The root is destroyed and recreated on every boot, ensuring a pristine environment.
*   **Declarative Persistence:** State is explicitly persisted using a combination of ZFS datasets and custom NixOS modules.
*   **Declarative Deployments:** Day-0 deployments are handled by `nixos-anywhere`, wrapped in a user-friendly script.

The primary source of truth for the project's design, architecture, and goals is the `README.md` file, which has just been comprehensively updated.

## 2. Your Task: Re-establish Context

To continue our work, you must first understand the project in its current state. Please perform the following actions:

1.  **Read the `README.md` file thoroughly.** This is the most critical step. The README contains detailed explanations of the ZFS layout, the impermanence mechanism, the persistence philosophy, the project structure, and the future roadmap.

2.  **Examine the workflow scripts.** To understand how the project is managed, read the contents of all shell scripts in the `bin/` directory.

3.  **Review the core configuration.** To understand the implementation, review the following key files:
    *   `flake.nix` (the main entry point)
    *   The files within `hosts/` (to see how individual machines are defined)
    *   The modules within `modules/nixos/profiles/`, especially `root-disk-profile.nix` and `persistence.nix`, which contain the core logic for the ZFS layout and persistence.

## 3. Our Immediate Next Step: ZFS Refactoring

Once you have absorbed the project context, we are ready to begin our next task.

**Our immediate, high-priority task is to refactor the ZFS dataset layout.**

*   **The Goal:** Promote the `user` dataset from its current incorrect location at `<pool>/safe/user` to a top-level parent dataset at `<pool>/user`.

*   **The "Why":** This is a conceptual cleanup to make the ZFS hierarchy more logical. The `safe` dataset is intended to mirror the system's root filesystem hierarchy for persistent state, and the root filesystem does not contain a `/user` directory. This change will correct that design flaw.

*   **Affected Files:** This change will primarily require modifications to:
    1.  `modules/nixos/profiles/root-disk-profile.nix` (to change the ZFS dataset definitions).
    2.  `modules/nixos/profiles/persistence.nix` (to adjust any logic that might be relying on the old path, ensuring home directories are still correctly persisted).

After you have completed your review of the project files and understand the immediate task, please confirm that you are ready to begin the ZFS refactoring.
