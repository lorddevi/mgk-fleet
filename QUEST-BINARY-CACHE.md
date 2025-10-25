# Quest: Local Nix Binary Cache

This document records the plan, design decisions, and implementation steps for creating a local Nix binary cache within the `mgk-fleet` project.

## 1. The Goal & The Problem

**The Problem:** Day-0 deployments and repeated test builds are slow due to the need to constantly re-download Nix packages from the official `cache.nixos.org` over the internet.

**The Goal:** To create a local, self-hosted binary cache on the LAN. All hosts in the fleet will be configured to query this local cache first, dramatically speeding up deployments.

## 2. The Chosen Technology: `attic`

We have chosen `attic` as the caching server software. It is a modern, robust, and feature-rich server. The cache must be **explicitly populated**; it does not act as a pull-through cache.

## 3. Current Status: MVP Achieved

The initial Minimum Viable Product (MVP) for the binary cache is complete and functional. The current state is as follows:

*   **Stage 1 [COMPLETED]:** A basic, functional `attic` server has been deployed on the `nix-cache` host, with full, zero-touch automation of the initial server setup.
*   **Stage 2 [COMPLETED]:** All client hosts are configured to use the new cache as a public substituter.
*   **Stage 2.5 [COMPLETED]:** Administrators (`root` and `ld`) are declaratively provided with an admin token, allowing them to push to the cache from any machine.
*   **Stage 3 [COMPLETED]:** The `attic-client` package is now automatically installed on all hosts that have the `attic-client` feature enabled, ensuring the `attic` command is available where needed.
*   **Stage 4 [COMPLETED]:** The `bin/attic-push` script is now fully functional, allowing for reliable pushing of Nix store contents from remote hosts to the cache.

### Design Decisions & Fixes

During the implementation of the `attic-push` script, several important fixes and design decisions were made:

1.  **Robust Remote Execution:** The initial version of the `attic-push` script attempted to pass a complex command string over SSH. This was fragile and caused issues with output streaming. The script was refactored to use an SSH here-document, which is a much more robust and reliable method for executing complex scripts on a remote host.

2.  **`explore-config` Integration:** The `attic-push` script now correctly uses the `explore-config` script to discover the IP address and SSH port of the target host. This leverages the declarative nature of the repository and avoids hardcoded values.

3.  **`attic-client` Dependency:** It was discovered that the `attic-push` script would fail on remote hosts if the `attic-client` package was not installed. This dependency is now explicitly handled by the `attic-client.nix` module.

## 4. The Next Frontier: Scaling and Hardening

While the MVP is functional, the `atticd` server currently logs errors during large pushes. These errors indicate that the default SQLite database is struggling to keep up with the load.

```
<atticd server error logs>
Oct 22 07:13:21 nix-cache atticd[7693]: Attic Server 0.1.0 (release)
Oct 22 07:13:21 nix-cache atticd[7693]: Running migrations...
Oct 22 07:13:21 nix-cache atticd[7693]: Starting API server...
Oct 22 07:13:21 nix-cache atticd[7693]: Listening on [::]:8080...
Oct 22 07:25:36 nix-cache atticd[7693]: 2025-10-22T11:25:36.904273Z ERROR attic_server::error: Database error: Failed to acquire connection from pool: Connection pool timed out: Connection pool timed out
Oct 22 07:25:36 nix-cache atticd[7693]:    0: attic_server::api::v1::upload_path::upload_path
Oct 22 07:25:36 nix-cache atticd[7693]:              at server/src/api/v1/upload_path.rs:113
Oct 22 07:25:36 nix-cache atticd[7693]:    1: tower_http::trace::make_span::request
Oct 22 07:25:36 nix-cache atticd[7693]:            with method=PUT uri=/_api/v1/upload-path version=HTTP/1.1
Oct 22 07:25:36 nix-cache atticd[7693]:              at /build/attic-0-unstable-2025-09-12-vendor/tower-http-0.5.2/src/trace/make_span.rs:109
Oct 22 07:25:36 nix-cache atticd[7693]: 2025-10-22T11:25:36.906211Z ERROR tower_http::trace::on_failure: response failed classification=Status code: 500 Internal Server Error latency=30400 ms
Oct 22 07:25:37 nix-cache atticd[7693]: 2025-10-22T11:25:37.718806Z ERROR attic_server::error: Database error: Failed to acquire connection from pool: Connection pool timed out: Connection pool timed out
Oct 22 07:25:37 nix-cache atticd[7693]: 2025-10-22T11:25:37.718894Z ERROR tower_http::trace::on_failure: response failed classification=Status code: 500 Internal Server Error latency=32597 ms
Oct 22 07:28:31 nix-cache atticd[7693]: 2025-10-22T11:28:31.684416Z ERROR attic_server::error: Database error: Failed to acquire connection from pool: Connection pool timed out: Connection pool timed out
Oct 22 07:28:31 nix-cache atticd[7693]: 2025-10-22T11:28:31.684764Z ERROR tower_http::trace::on_failure: response failed classification=Status code: 500 Internal Server Error latency=205424 ms
Oct 22 07:30:29 nix-cache atticd[7693]: 2025-10-22T11:30:29.066543Z ERROR attic_server::error: Database error: Failed to acquire connection from pool: Connection pool timed out: Connection pool timed out
Oct 22 07:30:29 nix-cache atticd[7693]: 2025-10-22T11:30:29.067979Z ERROR tower_http::trace::on_failure: response failed classification=Status code: 500 Internal Server Error latency=828122 ms
Oct 22 07:31:02 nix-cache atticd[7693]: 2025-10-22T11:31:02.635512Z ERROR attic_server::error: Database error: Failed to acquire connection from pool: Connection pool timed out: Connection pool timed out
Oct 22 07:31:02 nix-cache atticd[7693]: 2025-10-22T11:31:02.640431Z ERROR tower_http::trace::on_failure: response failed classification=Status code: 500 Internal Server Error latency=122219 ms
Oct 22 07:33:01 nix-cache atticd[7693]: 2025-10-22T11:33:01.100410Z ERROR attic_server::error: Database error: Failed to acquire connection from pool: Connection pool timed out: Connection pool timed out
Oct 22 07:33:01 nix-cache atticd[7693]: 2025-10-22T11:33:01.101458Z ERROR tower_http::trace::on_failure: response failed classification=Status code: 500 Internal Server Error latency=335120 ms
Oct 22 07:33:49 nix-cache systemd[1]: Stopping atticd.service...
</atticd server error logs>
```

## 5. Roadmap

The following tasks are planned to harden the binary cache and improve its performance and scalability:

1.  **Implement S3 Backend with MinIO:**
    *   Create a new service profile for MinIO at `modules/nixos/profiles/services/minio-server.nix`.
    *   Add the MinIO profile to the `nix-cache` role.
    *   Configure `atticd` to use the MinIO server as an S3 backend for storing cache data.

2.  **Implement PostgreSQL Backend:**
    *   Create a new service profile for PostgreSQL at `modules/nixos/profiles/services/postgresql-server.nix`.
    *   Add the PostgreSQL profile to the `nix-cache` role.
    *   Configure `atticd` to use the PostgreSQL database instead of the default SQLite database.

3.  **Investigate and Configure Chunking:**
    *   Research the "chunking" settings in `atticd`.
    *   Experiment with different chunking strategies to see if they can mitigate the database errors and improve performance during large pushes.

4.  **Resolve Server Log Errors:**
    *   After implementing the S3 and PostgreSQL backends and tuning the chunking settings, re-evaluate the `atticd` server logs to see if the database errors have been resolved. If not, further investigation will be required.