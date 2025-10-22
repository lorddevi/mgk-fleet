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
*   **Stage 2.5 [COMPLETED]:** Declaratively provide administrators (`root` and `ld`) with an admin token to allow them to push to the cache from any machine.

## 7. Quest Complete

With the successful implementation of declarative administrator access, all stages of this quest are now complete. The `mgk-fleet` project now possesses a fully autonomous, self-hosting binary cache. The server bootstraps itself from a zero state, clients are automatically configured to use it, and administrators are automatically provisioned with the credentials needed to manage it. This is a total victory.
