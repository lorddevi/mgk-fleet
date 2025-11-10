---
story_id: 1-0b-implement-binary-cache-solution
epic: Epic 1: Foundation Stabilization (RESTRUCTURED)
status: ready-for-dev
---

# Story: 1-0b-implement-binary-cache-solution

## Story

As an infrastructure engineer maintaining the MGK Fleet platform,
I want to deploy the selected S3 + MinIO with PostgreSQL binary cache solution as the default production configuration,
So that all nix-cache hosts use the reliable backend and no longer experience connection pool timeout errors during large cache operations.

## Acceptance Criteria

1. [ ] S3 + MinIO with PostgreSQL backend configured as default in nix-cache role
2. [ ] PostgreSQL service profile integrated with proper ZFS dataset configuration
3. [ ] MinIO service profile integrated with bucket creation automation
4. [ ] Service startup order verified: PostgreSQL → MinIO → Attic Bootstrap → Attic Daemon
5. [ ] sops-nix integration completed for MinIO credentials (eliminates deprecation warnings)
6. [ ] ZFS dataset for MinIO storage applied (follows PostgreSQL pattern)
7. [ ] Bootstrap script reorganization completed (move to lib/systemd/one-shot-bootstraps/)
8. [ ] Day-0 deployment validated on all nix-cache hosts
9. [ ] Large cache operations (>100GB) verified working in production
10. [ ] Documentation updated with production deployment instructions

## Prerequisites

- Story 1-0a completed (evaluation and implementation of alternatives)
- Selected solution: S3 + MinIO with PostgreSQL database
- PostgreSQL and MinIO service profiles created and tested
- Test deployment on nix-cache host successful

## Notes

**IMPLEMENTATION STATUS (from 1-0a):**
- PostgreSQL backend: Fully implemented, tested, and working
- MinIO S3 backend: Fully implemented, tested, and working
- Bootstrap fixes: Completed and validated
- Service ordering: PostgreSQL → MinIO → Attic working correctly
- Large cache operations: >100GB pushes work flawlessly

**OUTSTANDING ITEMS TO COMPLETE:**

1. **sops-nix Integration** - Migrate MinIO credentials to sops-nix
   - Current: Uses deprecated `accessKey`/`secretKey` settings
   - Target: Use `rootCredentialsFile` with sops-nix
   - Benefit: Fixes deprecation warnings, better security

2. **ZFS Dataset for MinIO** - Apply PostgreSQL pattern to MinIO storage
   - Dataset: `safe/var/lib/minio` with optimized settings
   - Settings: `atime=off`, `compression=zstd-19`, `recordsize=16K` (match PostgreSQL)
   - Location: `root-disk-profile.nix` conditional dataset

3. **Reorganize Bootstrap Scripts** - Move to dedicated directory
   - From: `lib/scripts/`
   - To: `lib/systemd/one-shot-bootstraps/`
   - Update all Nix configurations with new paths

4. **Make Default Configuration** - Update nix-cache role
   - Currently requires manual import of service profiles
   - Should be enabled by default for all nix-cache deployments
   - Update role file to automatically include PostgreSQL + MinIO + Attic

5. **Production Deployment** - Validate on all nix-cache hosts
   - Ensure day-0 deployment works without manual intervention
   - Verify large cache operations work in production environment
   - Update deployment documentation

**REFERENCE IMPLEMENTATIONS (from 1-0a):**
- PostgreSQL: `modules/nixos/profiles/services/postgresql-server.nix`
- MinIO: `modules/nixos/profiles/services/minio-server.nix`
- Attic: `modules/nixos/profiles/services/attic-server.nix`
- Bootstrap script: `lib/scripts/attic-config-server` (FIXED)
- Bucket creation: `lib/scripts/attic-create-minio-bucket` + systemd service

## Tasks/Subtasks

### Default Configuration
- [ ] Task 1: Update nix-cache role to include PostgreSQL + MinIO by default
  - [ ] Subtask 1.1: Modify modules/nixos/roles/nix-cache.nix to auto-import service profiles
  - [ ] Subtask 1.2: Ensure proper service ordering (PostgreSQL → MinIO → Attic)
  - [ ] Subtask 1.3: Configure Attic S3 storage backend by default
  - [ ] Subtask 1.4: Test role deployment on clean host

### sops-nix Integration
- [ ] Task 2: Migrate MinIO credentials to sops-nix
  - [ ] Subtask 2.1: Create sops-nix configuration for MinIO credentials
  - [ ] Subtask 2.2: Update minio-server.nix to use rootCredentialsFile
  - [ ] Subtask 2.3: Remove deprecated accessKey/secretKey settings
  - [ ] Subtask 2.4: Test credential loading and service startup
  - [ ] Subtask 2.5: Verify no deprecation warnings in logs

### ZFS Dataset for MinIO
- [ ] Task 3: Apply ZFS dataset pattern to MinIO storage
  - [ ] Subtask 3.1: Add conditional ZFS dataset for /var/lib/minio in root-disk-profile.nix
  - [ ] Subtask 3.2: Configure dataset with optimized settings (atime=off, compression=zstd-19, recordsize=16K)
  - [ ] Subtask 3.3: Test dataset creation on day-0 deployment
  - [ ] Subtask 3.4: Verify MinIO performance with ZFS dataset

### Script Reorganization
- [ ] Task 4: Reorganize bootstrap scripts to dedicated directory
  - [ ] Subtask 4.1: Create lib/systemd/one-shot-bootstraps/ directory
  - [ ] Subtask 4.2: Move attic-create-minio-bucket to new location
  - [ ] Subtask 4.3: Update all systemd service references to new path
  - [ ] Subtask 4.4: Test bootstrap services after reorganization

### Production Validation
- [ ] Task 5: Validate production deployment
  - [ ] Subtask 5.1: Deploy to all nix-cache hosts
  - [ ] Subtask 5.2: Verify day-0 deployment without manual intervention
  - [ ] Subtask 5.3: Test large cache operations (>100GB) in production
  - [ ] Subtask 5.4: Monitor logs for errors or warnings
  - [ ] Subtask 5.5: Document production deployment process

### Documentation
- [ ] Task 6: Update documentation
  - [ ] Subtask 6.1: Update binary cache documentation
  - [ ] Subtask 6.2: Add troubleshooting guide for common issues
  - [ ] Subtask 6.3: Document service profile usage
  - [ ] Subtask 6.4: Update deployment guide with new configuration

## Dev Notes

**FROM STORY 1-0a - IMPLEMENTATION COMPLETE:**

The following have already been implemented and tested in story 1-0a:

✅ **PostgreSQL Backend:**
- Service profile: `modules/nixos/profiles/services/postgresql-server.nix`
- ZFS dataset: `safe/var/lib/postgresql` with optimized settings
- Memory tuning: shared_buffers=2GB, effective_cache_size=4GB, work_mem=8MB
- Socket-based connection: `postgresql:///atticd`
- Day-0 deployment working

✅ **MinIO S3 Backend:**
- Service profile: `modules/nixos/profiles/services/minio-server.nix`
- Bucket creation: `attic-create-minio-bucket.service` (one-shot)
- S3 configuration in Attic with proper credentials
- Day-0 deployment working

✅ **Bootstrap Fixes:**
- Script execution order fixed in `lib/scripts/attic-config-server`
- JWT generation format fixed (base64-encoded PEM)
- Environment variable name fixed (RS256)
- All tests passing (6 tests in bin/tests/)

**REFERENCE FILES:**
- `modules/nixos/profiles/services/postgresql-server.nix` - PostgreSQL service profile
- `modules/nixos/profiles/services/minio-server.nix` - MinIO service profile
- `modules/nixos/profiles/services/attic-server.nix` - Attic server configuration
- `lib/scripts/attic-config-server` - Fixed bootstrap script
- `lib/scripts/attic-create-minio-bucket` - Bucket creation script
- `bin/tests/test_attic_*.py` - Test suite (6 tests)

**WHAT'S LEFT:**
This story focuses on completing the production deployment by:
1. Making the solution the default configuration
2. Migrating to sops-nix (security improvement)
3. Applying ZFS optimization to MinIO (performance)
4. Reorganizing scripts (maintainability)
5. Production validation and documentation

## Dev Agent Record

### Context Reference

- Story Context: 1-0b-implement-binary-cache-solution.context.xml (created 2025-11-09)

### Agent Model Used

### Debug Log References

### Completion Notes List

