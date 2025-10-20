# Quest: Local Nix Binary Cache

This document records the plan, design decisions, and implementation steps for creating a local Nix binary cache within the `mgk-fleet` project.

## 1. The Goal & The Problem

**The Problem:** Day-0 deployments and repeated test builds are slow due to the need to constantly re-download Nix packages from the official `cache.nixos.org` over the internet.

**The Goal:** To create a local, self-hosted binary cache on the LAN. All hosts in the fleet will be configured to query this local cache first before falling back to the official cache. This will dramatically speed up deployments by serving packages from a fast, local source.

## 2. The Chosen Technology: `attic`

After consideration, we have chosen `attic` as the caching server software. It is a modern, robust, and feature-rich server with a clear path for future enhancements.

**Key Realization:** The cache must be **explicitly populated**. It will not automatically download packages that clients request. Our workflow must account for this.

## 3. Staged Implementation

To manage complexity, the implementation is broken into four stages:

*   **Stage 1 [COMPLETED]:** Deploy a basic, functional `attic` server on the `nix-cache` host. This includes the full, zero-touch automation of the initial server setup (token generation, cache creation).
*   **Stage 2 (Next):** Configure client hosts to use the new cache and verify that it is working correctly.
*   **Stage 3 (Future Quest):** Develop a workflow and scripts (`populate-binary-cache.sh`) to easily and automatically populate the cache with required packages.
*   **Stage 4 (Future Quest):** Enhance the `attic` server by migrating its backend to PostgreSQL and its storage to a self-hosted S3-compatible service like MinIO.

## 4. Architectural Deep Dive & Key Discoveries

The journey to a fully automated server revealed several critical insights that now form the core of our design.

### Architectural Pattern: Self-Aware Modules via `specialArgs`

A key goal was to make the `nix-cache` role a self-contained "magic wand." However, the `attic-server.nix` module needed to know the path to a host-specific secret (`hosts/<hostname>/secrets/attic/attic-server.jwt`).

**Solution:** We modified `lib/hosts.nix` to pass the `hostName` down to every module using the `specialArgs` feature of `nixosSystem`.

```nix
# In /lib/hosts.nix
mkSystem = hostName: nixpkgs.lib.nixosSystem {
  specialArgs = { inherit inputs hostName; }; # hostName is now available to all modules
  # ...
};
```

This allows the `attic-server.nix` module to accept `hostName` as an argument and dynamically construct the correct path to its own secret, keeping the host-level configuration pristine.

### The Great Race Condition & The Restart Strategy

The most significant challenge was a subtle, multi-layered race condition during the first boot:

1.  `systemd` would start the `atticd.service`.
2.  Our `attic-bootstrap.service` would start at the same time.
3.  The bootstrap script was so fast that it would send API commands to `atticd` *before* the server had finished its internal database migrations. This resulted in `InternalServerError` responses and a failed bootstrap.

**Solution:** After many failed attempts at more delicate solutions, we settled on a heavy-handed, but maximally robust, strategy. The bootstrap script now intentionally restarts the `atticd` service after a brief pause.

The sequence is as follows:
1.  The script performs a sanity check to ensure `atticd` is listening.
2.  It pauses for 2 seconds.
3.  It issues `systemctl restart atticd.service`.
4.  It performs the sanity check *again*, waiting for the freshly restarted server to be ready.
5.  It then proceeds with the main bootstrap logic.

This tactical restart forces the `atticd` server into a known-good state, as its database file will have been created on the first startup, making the second startup instant and reliable.

### Packaging Internal Scripts: `writeShellApplication`

The `attic-bootstrap.service` runs a custom script, `lib/scripts/attic-config-server`. This script requires several command-line tools (`curl`, `gawk`, `attic`, etc.).

**Solution:** A `systemd` service runs in a minimal environment. To provide the necessary tools, we packaged the script as a Nix derivation using `pkgs.writeShellApplication`. This allowed us to explicitly declare all required dependencies as `runtimeInputs`, ensuring the script's environment is complete and reproducible.

```nix
# In attic-server.nix
let
  attic-config-server-pkg = pkgs.writeShellApplication {
    name = "attic-config-server";
    runtimeInputs = with pkgs; [ coreutils gnugrep gawk curl inputs.attic.packages... ];
    text = builtins.readFile ../../../../lib/scripts/attic-config-server;
  };
in # ...
```

### `systemd` Service Nuances

We discovered several other `systemd` behaviors that required specific solutions:

*   **One-Shot Condition:** To ensure the bootstrap service only runs once, we use `ConditionPathExists=!/persist/etc/attic/ld-master.token`. However, this check was running before ZFS datasets were mounted. We solved this by adding `zfs-mount.service` to the `after` and `wants` directives of the service.
*   **`$HOME` Environment:** The script failed because it needed the `$HOME` variable to run `attic login`. We solved this by adding `Environment = "HOME=/root";` to the `serviceConfig`.
*   **Declarative Symlink:** To ensure the admin token at `/persist/etc/attic/ld-master.token` is always linked to `/etc/attic/ld-master.token` after our ephemeral reboots, we added a `systemd.tmpfiles.rules` entry to create the link on every boot.

## 5. Progress Log

*   **[COMPLETED]** Initial `attic-server.nix` profile and `nix-cache` role/host created.
*   **[COMPLETED]** Iteratively debugged and fixed the `atticd` service configuration.
*   **[COMPLETED]** Developed a feature-complete, idempotent manual bootstrap script (`lib/scripts/attic-config-server`).
*   **[COMPLETED]** Refactored the module system to use `specialArgs` to pass `hostName` to modules.
*   **[COMPLETED]** Packaged the bootstrap script as a Nix derivation with explicitly declared dependencies.
*   **[COMPLETED]** Implemented and debugged the one-shot `systemd` service, solving multiple environment and timing issues.
*   **[COMPLETED]** Solved the final race condition by implementing a service restart strategy within the bootstrap script.
*   **[COMPLETED]** **Stage 1 is complete.** The `nix-cache` host now deploys into a fully autonomous, operational state with no manual intervention required.

## 6. Next Steps

With the server-side automation complete, the next quest is **Stage 2: Client Configuration**.

1.  **Create `bin/attic-fetch-keys`:** Create a new script to replace the obsolete `attic-fetch-pub-key`. This script will connect to a running `nix-cache` server and fetch both the `master` cache's public key and the `ld-master.token` admin token. It will save them to `secrets/attic/`.
2.  **Refactor `hosts/common/attic-client.nix`:** Rewrite the common client configuration module to be functional. It should read the public key from `secrets/attic/master.pub` and configure all hosts in the fleet to use `nix-cache.mgk.global` as a substituter.
3.  **Enable Client Configuration:** Re-enable the `attic-client.nix` import in `hosts/common/default.nix` to activate the binary cache across the entire fleet.
