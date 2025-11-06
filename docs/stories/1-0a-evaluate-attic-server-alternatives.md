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
  - [x] Subtask 0.3: Test bootstrap sequence on fresh nix-cache host deployment
  - [x] Subtask 0.4: Verify `attic cache info master` works immediately after initial boot
  - [x] Subtask 0.5: Document the fix and verify no manual intervention needed
  - [x] **BLOCKER RESOLVED**: attic-config-server now creates token BEFORE sanity checks

### Investigation & Documentation
- [ ] Task 1: Analyze current Attic server deployment and configuration (AC: #1)
  - [ ] Subtask 1.1: Review attic-server.nix module configuration
  - [ ] Subtask 1.2: Examine attic-config-server script and bootstrap process
  - [ ] Subtask 1.3: Document SQLite database limitations and connection pooling settings
  - [Subtask 1.4: Collect and analyze server error logs showing timeout patterns]

### Alternative Evaluation: S3 + MinIO
- [ ] Task 2: Evaluate MinIO S3 backend as storage backend (AC: #2)
  - [ ] Subtask 2.1: Research MinIO server NixOS integration and configuration
  - [ ] Subtask 2.2: Design MinIO service profile for nix-cache host
  - [ ] Subtask 2.3: Analyze Attic S3 backend configuration requirements
  - [ ] Subtask 2.4: Estimate implementation effort and migration complexity
  - [ ] Subtask 2.5: Assess scalability benefits and storage cost implications

### Alternative Evaluation: PostgreSQL
- [ ] Task 3: Evaluate PostgreSQL database backend (AC: #3)
  - [ ] Subtask 3.1: Research PostgreSQL server NixOS integration
  - [ ] Subtask 3.2: Design PostgreSQL service profile for nix-cache host
  - [ ] Subtask 3.3: Analyze Attic PostgreSQL backend configuration
  - [ ] Subtask 3.4: Estimate database migration effort from SQLite
  - [ ] Subtask 3.5: Assess connection pooling and performance benefits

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

### File List
