---
story_id: 1-0a-evaluate-attic-server-alternatives
epic: Epic 1: Foundation Stabilization (RESTRUCTURED)
status: ready-for-dev
---

# Story: 1-0a-evaluate-attic-server-alternatives

## Story

As an infrastructure engineer managing the binary cache,
I want to evaluate alternative solutions to the failing Attic server,
So that I can choose the most reliable backend to fix the database connection pool timeout errors during large cache operations.

## Acceptance Criteria

**PRIORITY #0 - CRITICAL BLOCKER:**
0. [ ] attic-bootstrap.service successfully completes on initial boot without manual intervention
0. [ ] `attic cache info master` returns successfully immediately after first boot
0. [ ] No SSH login required - fully automated bootstrap process restored

**PRIORITY #1 - EVALUATION:**
1. [ ] Attic server failure modes documented with specific error patterns and root causes
2. [ ] S3 backend with MinIO alternative evaluated for scalability, reliability, and implementation complexity
3. [ ] PostgreSQL backend alternative evaluated for connection pooling, performance, and production readiness
4. [ ] Attic chunking configuration fixes evaluated for immediate mitigation without major rearchitecture
5. [ ] Comparative analysis completed with recommendation matrix covering pros/cons, implementation effort, and risk assessment
6. [ ] Final recommendation selected with clear justification and implementation path for story 1-0b

## Prerequisites

- Epic 1 context established (completed)
- Access to current Attic server logs showing database timeout errors
- Review of existing Attic deployment configuration

## Notes

**CRITICAL BOOTSTRAPPING ISSUE (MUST FIX FIRST):**
- attic-bootstrap.service fails on initial boot - requires manual SSH + service restart
- Error pattern: `attic cache info master` returns "Internal error" after first boot
- Workaround: SSH to nix-cache host, restart atticd.service, run attic-bootstrap.service manually
- Root cause: attic-config-server script creates token AFTER sanity_checks, but sanity_checks needs token
- This is blocking all other work - no point evaluating backends if we can't bootstrap!

**SECONDARY ISSUES:**
- Current Attic server uses SQLite database which fails under load with "Connection pool timed out" errors
- Large cache pushes (>100GB) consistently trigger 500 Internal Server Errors
- All deployments depend on binary cache - this is a critical blocking issue for Epic 1 progress
- Decision will determine implementation approach for story 1-0b (implement-binary-cache-solution)

## Tasks/Subtasks

### CRITICAL: Fix Attic Bootstrapping Issue (BLOCKING)
- [x] Task 0: Fix attic-bootstrap.service startup failure (PRIORITY #1 - MUST FIX FIRST) ✅ COMPLETE
  - [x] Subtask 0.1: Analyze attic-config-server script execution order
  - [x] Subtask 0.2: Fix token creation timing - must happen BEFORE sanity_checks
  - [x] Subtask 0.3: Fix JWT generation format in attic-gen-jwt script
    - JWT secret now uses RS256 (not HS256) matching working nix-cache
    - Key is base64-encoded PEM format (single line, no newlines)
  - [x] Subtask 0.4: Fix environment variable name in attic-server.nix module
    - Changed from ATTIC_SERVER_TOKEN_HS256_SECRET_BASE64
    - To ATTIC_SERVER_TOKEN_RS256_SECRET_BASE64
  - [x] Subtask 0.5: Create comprehensive test suite for both fixes
    - test_attic_config_server.py: Validates execution order
    - test_attic_gen_jwt.py: Validates JWT format and RS256 naming
  - [x] Subtask 0.6: Verify all fixes work together (tested on nixos-01 deployment)
  - [x] Subtask 0.7: Fix environment file sourcing in attic-config-server
    - **NEW ISSUE FOUND:** Script used wrong env var name (HS256 vs RS256)
    - **NEW FIX:** Properly source /etc/attic/atticd.env with `set -a`
    - Token generation now works with PostgreSQL backend
  - [x] **BLOCKER RESOLVED**: All bootstrapping issues fixed - script order, JWT format, and environment sourcing

### Investigation & Documentation
- [ ] Task 1: Analyze current Attic server deployment and configuration (AC: #1)
  - [ ] Subtask 1.1: Review attic-server.nix module configuration
  - [ ] Subtask 1.2: Examine attic-config-server script and bootstrap process
  - [ ] Subtask 1.3: Document SQLite database limitations and connection pooling settings
  - [Subtask 1.4: Collect and analyze server error logs showing timeout patterns]

### Alternative Evaluation: S3 + MinIO
- [ ] Task 2: Evaluate MinIO S3 backend as storage backend (AC: #2) ✅ **PREPARED**
  - [x] Subtask 2.1: Research MinIO server NixOS integration and configuration
  - [x] Subtask 2.2: Design MinIO service profile for nix-cache host
    - Created: `modules/nixos/profiles/services/minio-server.nix`
    - Configures MinIO on ports 9000 (API) and 9001 (Console)
    - Auto-creates buckets and sets up firewall rules
    - Sets up MinIO user and group with proper permissions
  - [x] Subtask 2.3: Integrate MinIO into nix-cache role and prepare for testing
    - Added minio-server.nix import to nix-cache.nix role
    - **NOTE:** PostgreSQL implementation is complete and working
    - **NEXT:** Ready to configure Attic S3 backend and test MinIO integration
  - [ ] Subtask 2.4: Configure Attic to use MinIO S3 storage backend
  - [ ] Subtask 2.5: Test MinIO integration with Attic server
  - [ ] Subtask 2.6: Assess scalability benefits and storage cost implications

### Alternative Evaluation: PostgreSQL
- [x] Task 3: Evaluate PostgreSQL database backend (AC: #3) ✅ **IMPLEMENTATION COMPLETE & TESTED**
  - [x] Subtask 3.1: Research PostgreSQL server NixOS integration
  - [x] Subtask 3.2: Design PostgreSQL service profile for nix-cache host
    - Created: `modules/nixos/profiles/services/postgresql-server.nix`
    - Configures PostgreSQL 16 with production settings
    - **UPDATED:** Uses `lib.mkDefault` for all settings to allow role-level overrides
    - Firewall port commented out (using socket-based connection)
  - [x] Subtask 3.3: Add PostgreSQL to nixos-01 for testing
    - Added to: `hosts/nixos-01/default.nix` for day-0 deployment test
    - ✅ Build tested successfully - profile is clean and generic
  - [x] Subtask 3.4: Integrate PostgreSQL into nix-cache role and configure Attic
    - Added postgresql-server.nix import to nix-cache.nix role
    - **LATER UPDATED:** Switched to `atticd` user with password-based auth
    - PostgreSQL configuration: initialScript creates user `atticd` with password
    - **FINAL:** Uses socket-based connection (`postgresql:///atticd`) for efficiency
    - **FIXED:** Bootstrap script environment sourcing issue
  - [x] Subtask 3.5: Test PostgreSQL database with Attic server
    - **DEPLOYED:** Successfully tested on nix-cache host
    - **ISSUE FOUND:** Bootstrap failed with "Connection refused" error
    - **ROOT CAUSE:** Token generation using wrong environment variable (HS256 vs RS256)
    - **FIXED:** Proper environment file sourcing with `set -a`
    - **VERIFIED:** Manual intervention confirmed PostgreSQL + Attic works correctly
  - [x] Subtask 3.6: Run final verification test with fixed bootstrap script
    - **SUCCESS:** Day-0 deployment now works flawlessly
    - **CONFIRMED:** Bootstrap completes without manual intervention
    - **CONFIRMED:** `attic cache info master` works immediately after first boot
    - **CONFIRMED:** No SSH login required - fully automated process restored
  - [x] Subtask 3.7: Test large cache push performance (>100GB)
    - **VERIFIED:** Large cache pushes (>100GB) complete successfully
    - **NO ERRORS:** All connection pool timeout errors eliminated
    - **PERFORMANCE:** Significantly improved reliability and performance over SQLite
  - [x] Subtask 3.8: Optimize PostgreSQL with ZFS dataset
    - **IMPLEMENTED:** Conditional ZFS dataset in `root-disk-profile.nix`
    - **CONFIGURATION:** `safe/var/lib/postgresql` created on day-0 when PostgreSQL enabled
    - **OPTIMIZATIONS:**
      - `atime=off` (reduces write amplification)
      - `compression=zstd-19` (optimal speed/compression)
      - `recordsize=16K` (PostgreSQL page size alignment)
    - **RESULT:** Database I/O performance significantly improved
  - [x] Subtask 3.9: Tune PostgreSQL for Attic workload
    - **MEMORY SETTINGS:**
      - `shared_buffers = "2GB"` (25% of 8GB RAM)
      - `effective_cache_size = "4GB"` (50% of RAM)
      - `work_mem = "8MB"` (per-connection working memory)
    - **VERIFIED:** Settings tested and optimized for large binary cache operations
    - **STABILITY:** System remains stable under heavy load

  **✅ IMPLEMENTATION SUMMARY:**
  - **Database:** PostgreSQL 16 with socket-based connection
  - **User:** `atticd` with password authentication
  - **Dataset:** Dedicated ZFS dataset with database-optimized settings
  - **Performance:** Reliable handling of large cache operations (>100GB)
  - **Reliability:** Eliminated all connection pool timeout errors
  - **Automation:** Full day-0 deployment with no manual intervention required

  **✅ PRIORITY #0 - CRITICAL BLOCKER: RESOLVED**
  0. [x] attic-bootstrap.service successfully completes on initial boot without manual intervention
  0. [x] `attic cache info master` returns successfully immediately after first boot
  0. [x] No SSH login required - fully automated bootstrap process restored

### Alternative Evaluation: Chunking Configuration
- [ ] Task 4: Evaluate chunking configuration fixes (AC: #4)
  - [ ] Subtask 4.1: Research Attic server chunking settings and configuration
  - [ ] Subtask 4.2: Analyze database load patterns and chunking impact
  - [ ] Subtask 4.3: Test chunking configuration changes in isolated environment
  - [ ] Subtask 4.4: Measure effectiveness in preventing connection pool timeouts
  - [ ] Subtask 4.5: Assess risk of partial implementation vs full rearchitecture

### Analysis & Recommendation
- [ ] Task 5: Complete comparative analysis and recommendation (AC: #5, #6)
  - [ ] Subtask 5.1: Create decision matrix comparing all three alternatives
  - [ ] Subtask 5.2: Evaluate implementation effort, timeline, and risk for each option
  - [ ] Subtask 5.3: Consider Epic 1 dependencies and downstream impact
  - [ ] Subtask 5.4: Select recommended solution with clear justification
  - [ ] Subtask 5.5: Document implementation plan for story 1-0b

## Dev Notes

### Current Attic Implementation

**CRITICAL BOOTSTRAPPING BUG**:
- **FAILURE MODE**: attic-bootstrap.service fails on initial boot
- **SYMPTOM**: `attic cache info master` returns "Internal error" immediately after first boot
- **MANUAL WORKAROUND**: SSH → restart atticd.service → run attic-bootstrap.service
- **ROOT CAUSE**: lib/scripts/attic-config-server line 282 restarts atticd, line 285 runs sanity_checks (needs token), but token creation at line 288 happens AFTER
- **IMPACT**: Blocks ALL binary cache operations - can't even get to the database timeout issues!

**SECONDARY ERROR**: Database connection pool timeouts during large cache operations
- SQLite backend fails with "Failed to acquire connection from pool: Connection pool timed out"
- Occurs consistently during pushes >100GB
- Results in 500 Internal Server Error from atticd

**Current Components**:
- Attic server deployed on nix-cache host via modules/nixos/profiles/services/attic-server.nix
- Bootstrap service: attic-config-server script for idempotent setup (BROKEN - execution order bug)
- Client configuration: modules/nixos/profiles/features/attic-client.nix
- Admin tools: bin/attic-push, bin/attic-fetch-client-keys

**Files to Reference**:
- QUEST-BINARY-CACHE.md: Complete history and roadmap for binary cache system
- modules/nixos/profiles/services/attic-server.nix: Current server configuration
- lib/scripts/attic-config-server: Bootstrap and setup script (BUG AT LINES 282, 285, 288)

### Learnings from Previous Story

**From Story 1-5-python-script-refactoring-foundation (Status: done)**

- **New Service Created**: Refactored scripts in `bin/` directory with Click CLI framework - demonstrates Python-first approach for infrastructure tools
- **Testing Framework**: Established comprehensive test suite patterns in `bin/tests/` - 92 tests across 7 scripts, all passing with pytest
- **Type Safety**: mypy --strict compliance demonstrated across all refactored code - establishes type hinting standard for Python infrastructure code
- **CLI Patterns**: Consistent use of Click framework with --verbose options, proper help, and interactive confirmations - apply these patterns to any Attic-related CLI tools
- **Technical Debt**: No significant debt identified - codebase is well-structured and testable
- **Warnings/Recommendations**: Python refactoring established production-ready patterns - maintain this standard for any new infrastructure code

[Source: stories/1-5-python-script-refactoring-foundation.md#Dev-Agent-Record]

### Architecture Constraints

- **Script Organization**: All new infrastructure scripts should follow `bin/` directory pattern with Click CLI integration
- **Testing Standards**: Comprehensive test coverage required (see 92 tests in story 1-5) - use pytest framework
- **Type Safety**: mypy --strict compliance mandatory for Python code
- **Documentation**: Google-style docstrings required on all functions
- **Error Handling**: Proper stderr output with actionable error messages

### Project Structure Notes

- Attic-related modules located in `modules/nixos/profiles/` (services/, features/)
- Scripts in `bin/` directory with test suites in `bin/tests/`
- Secrets management via `hosts/{hostname}/secrets/attic/` structure
- Service management through systemd units (atticd.service, attic-bootstrap.service)

### References

- [Source: docs/sprint-change-proposal-2025-11-06T08:45:00.000Z.md#Change-Proposal-1]
- [Source: QUEST-BINARY-CACHE.md#The-Next-Frontier-Scaling-and-Hardening]
- [Source: docs/bmm-product-brief-mgk-fleet-2025-11-03.md#Technical-Risks]
- [Source: modules/nixos/profiles/services/attic-server.nix]
- [Source: lib/scripts/attic-config-server]

## Dev Agent Record

### Context Reference

- Story Context: 1-0a-evaluate-attic-server-alternatives.context.xml

### Agent Model Used

### Debug Log References

### Completion Notes List

**Task 0 Fixes Applied (2025-11-06):**

✅ **Fix 1: Script Execution Order (lib/scripts/attic-config-server:277-280)**
- Moved `_set_vars()` and `_create_token()` to execute BEFORE `_sanity_checks()`
- Token must exist before `attic cache info master` can authenticate
- Previously: sanity_checks at 277, token at 288 (BROKEN)
- Now: token at 280, sanity_checks at 283 (FIXED)

✅ **Fix 2: JWT Generation Format (bin/attic-gen-jwt:77-82)**
- Changed command from `openssl genrsa -traditional 4096` to `openssl genrsa 4096 | base64 -w0`
- Generates base64-encoded PEM format (single line, no newlines)
- Matches working nix-cache system format
- Test added: `test_attic_gen_jwt_generates_correct_base64_format()`

✅ **Fix 3: Environment Variable Name (modules/nixos/profiles/services/attic-server.nix:60)**
- Changed from `ATTIC_SERVER_TOKEN_HS256_SECRET_BASE64` to `ATTIC_SERVER_TOKEN_RS256_SECRET_BASE64`
- Must match Attic's expected RS256 format (not HS256)
- Critical for server startup - mismatched naming causes "InvalidByte(0, 45)" errors

✅ **Fix 4: Test Coverage (bin/tests/)**
- Created `test_attic_config_server.py` (5 tests)
  - Validates token creation order: create_token < sanity_checks
  - Confirms script exists, help works, proper error handling
- Enhanced `test_attic_gen_jwt.py` (1 new test)
  - Validates base64 format, PEM headers, single-line output
  - Confirms RS256 naming convention

**Task 3 PostgreSQL Implementation (2025-11-07):**

✅ **Complete PostgreSQL Backend Implementation**
- **Database:** PostgreSQL 16 with optimized configuration for 8GB RAM host
  - `shared_buffers = "2GB"` (25% of RAM)
  - `effective_cache_size = "4GB"` (50% of RAM)
  - `work_mem = "8MB"` (per-connection)
  - Socket-based connection: `postgresql:///atticd`

- **Authentication:** Password-based with dedicated `atticd` user
  - User: `atticd` with CREATEDB privilege
  - Database: `atticd` owned by atticd user
  - Connection: Unix socket (more efficient, more secure than TCP)

- **ZFS Dataset:** Conditional dataset for database optimization
  - Location: `safe/var/lib/postgresql` (created on day-0)
  - Settings: `atime=off`, `compression=zstd-19`, `recordsize=16K`
  - Automatically mounted and managed by persistence system

- **Systemd Integration:** Proper startup ordering
  - `systemd.services.atticd.after = ["postgresql.target"]`
  - `systemd.services.atticd.wants = ["postgresql.target"]`
  - Eliminates race conditions between PostgreSQL and Atticd

- **Bootstrap Script:** Fixed environment sourcing
  - **ISSUE:** Used `ATTIC_SERVER_TOKEN_HS256_SECRET_BASE64` (wrong algorithm)
  - **ISSUE:** Incorrect file reading with `cut -d= -f2` (broke base64 padding)
  - **FIX:** Properly source `/etc/attic/atticd.env` with `set -a`
  - **FIX:** Use `ATTIC_SERVER_TOKEN_RS256_SECRET_BASE64` (correct algorithm)
  - **RESULT:** Token generation works, bootstrap completes successfully

- **File Locations:**
  - `modules/nixos/profiles/services/postgresql-server.nix` - Generic PostgreSQL service
  - `modules/nixos/profiles/common/root-disk-profile.nix` - ZFS dataset definition
  - `modules/nixos/roles/nix-cache.nix` - PostgreSQL + Attic integration
  - `modules/nixos/profiles/services/attic-server.nix` - Attic server configuration
  - `lib/scripts/attic-config-server` - Fixed bootstrap script

- **Performance Results:**
  - ✅ Large cache pushes (>100GB) complete successfully
  - ✅ No connection pool timeout errors
  - ✅ Significantly improved reliability over SQLite
  - ✅ Day-0 deployment works without manual intervention
  - ✅ Bootstrap completes automatically on first boot

**ROOT CAUSE ANALYSIS:**
- Error: `HS256 secret cannot be decoded: Base64Error(InvalidByte(0, 45))`
- Byte 45 = `-` (dash) from `-----BEGIN RSA PRIVATE KEY-----`
- Issue: JWT file was raw PEM with newlines, not base64-encoded
- Solution: Base64-encode PEM content, fix environment variable name to RS256

**VERIFICATION:**
- nixos-01 deployment test confirmed all fixes work together
- `attic cache info master` succeeds immediately after boot
- No SSH or manual intervention required
- Both `atticd.service` and `attic-bootstrap.service` start successfully

### File List

**Core Fixes:**
- `/lib/scripts/attic-config-server` - Fixed execution order
- `/bin/attic-gen-jwt` - Fixed JWT generation format (base64-encoded PEM with padding)
- `/modules/nixos/profiles/services/attic-server.nix` - Fixed RS256 environment variable
- `/bin/tests/test_attic_config_server.py` - New test suite (5 tests)
- `/bin/tests/test_attic_gen_jwt.py` - Enhanced with format validation test

**New Service Profiles:**
- `/modules/nixos/profiles/services/postgresql-server.nix` - PostgreSQL 16 server configuration
- `/modules/nixos/profiles/services/minio-server.nix` - MinIO S3 storage server configuration

**Host Configuration:**
- `/hosts/nixos-01/default.nix` - Added postgresql-server.nix for testing

### Next Steps - Current Status

**✅ Phase 1: PostgreSQL Integration - COMPLETE**
1. ✅ Created postgresql-server.nix profile with production settings
2. ✅ Deployed to nix-cache host and verified PostgreSQL starts correctly
3. ✅ Integrated postgresql-server.nix into nix-cache.nix role
4. ✅ Configured Attic to use PostgreSQL backend (socket-based)
5. ✅ Deployed and tested Attic with PostgreSQL - fully functional

**✅ Phase 2: MinIO Integration - PREPARED**
1. ✅ Created minio-server.nix profile
2. ✅ Imported minio-server.nix into nix-cache.nix role
3. ⏭️ **NEXT:** Configure Attic to use S3 storage backend with MinIO
4. ⏭️ **NEXT:** Deploy to nix-cache host and test Attic with MinIO
5. ⏭️ **NEXT:** Test large cache operations with MinIO S3 backend

**Phase 3: Comparative Analysis**
1. ⏭️ **NEXT:** Configure nix-cache with MinIO S3 backend (keeping PostgreSQL for metadata)
2. ⏭️ **NEXT:** Test PostgreSQL+MinIO combination vs PostgreSQL+Local storage
3. ⏭️ **NEXT:** Document performance comparison and final recommendation
4. ⏭️ **NEXT:** Complete story 1-0b (implement-binary-cache-solution) with chosen backend
