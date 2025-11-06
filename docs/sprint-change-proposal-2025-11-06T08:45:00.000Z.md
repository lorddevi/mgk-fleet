# Sprint Change Proposal: Epic 1 Restructuring for Arda Foundation Stabilization

**Date:** 2025-11-06T08:45:00.000Z
**Author:** Gandalf the Black, Product Manager
**Project:** MGK Fleet (Arda)
**Level:** 4 - Enterprise-Level Infrastructure Platform
**Change Scope:** Epic-Level Reorganization

---

## Section 1: Issue Summary

### Problem Statement

The current Epic 1 contains forward-looking **Clan-emulation work** (installation system, CLI framework, help system, age-secrets) while the **immediate priorities** require **stabilizing the existing foundation** through critical bug fixes and establishing a central configuration system.

This misalignment forces development work on infrastructure that will be replaced before addressing:
1. **Binary cache server issues** - Attic server has problems preventing productive work
2. **Critical system bugs** - mdmon service failures, kernel core dumps disabled
3. **Rebranding requirements** - Project must be renamed from 'mgk-fleet' to 'arda' before any 'arda' naming in configurations
4. **Centralized configuration** - Need etc/arda-config.nix before building on it

### Context and Discovery

The issue was discovered during sprint planning review. Epic 1 currently includes:
- **1-1:** Project structure foundation (waits for Arda CLI)
- **1-2:** Basic CLI framework (builds 'arda' tool before rebranding)
- **1-3:** Installation system core (this IS Clan emulation work!)
- **1-4:** Age-based secrets management (depends on config system)
- **1-8:** Help system documentation (documents tools planned for replacement)

These items should be deferred to later epics while immediate stabilization work is prioritized.

### Evidence of Misalignment

**Impact on Development Velocity:**
- Building tools that will be immediately replaced
- Deferring critical production issues (binary cache, mdmon)
- Creating documentation for CLI that doesn't exist yet
- Working on Clan emulation before stabilizing foundation

**Technical Evidence:**
- **34 files** contain "mgk-fleet" references requiring rebranding
- Binary cache server (Attic) has known problems
- Current Epic 1 scope assumes 'arda' naming before project renamed
- PRD line 22 and 45 reference Clan-inspired architecture but current path skips to it directly

---

## Section 2: Impact Analysis

### Epic Impact: Epic 1 Restructuring Required

**Current Epic 1 CANNOT be completed as originally planned** because priorities have shifted to foundation stabilization before innovation.

**Stories to MOVE to Future Epics (4 stories):**
- **1-1:** Project structure repository foundation → **Epic 8** (after rebranding)
- **1-2:** Basic CLI framework with Arda command → **Epic 2-3** (after rebranding)
- **1-3:** Installation system core logic → **Epic 8-9** (Clan emulation work)
- **1-4:** Age-based secrets management → **Epic 2** (after config system)
- **1-8:** Help system documentation → **Epic 2-3** (after CLI tool)

**Stories to KEEP in Epic 1 (4 stories):**
- **1-5:** Python script refactoring ✓ (COMPLETE - good foundation)
- **1-6:** Testing infrastructure ✓ (has basic tests at bin/tests/)
- **1-7:** Basic configuration management ✓ (rework to focus on stability)
- **1-10:** Basic deployment validation ✓ (good end-of-epic task)

### Story Impact: New Epic 1 Stories Required (HIGHEST Priority)

**ADD Priority Stories to Epic 1:**

1. **Binary Cache Server Troubleshooting**
   - Fix Attic server issues or implement alternative
   - Must be working perfectly before other features
   - Impacts: Epic 5 (binary cache system), all build/deploy operations

2. **Rebranding: mgk-fleet → arda**
   - Rename project directory
   - Update all 34+ file references
   - Audit and replace in scripts, configs, docs
   - CRITICAL: Must complete BEFORE any 'arda' naming in configs

3. **Central Configuration File System**
   - Create etc/arda-config.nix
   - Integrate into flake.nix
   - Define binary cache configuration variables
   - Enables: Zone/network config, host variables

4. **Host Variable System**
   - Design variable architecture
   - Implement target_address for each host
   - Support DHCP hosts (no static IP)
   - Enables: Future host management without IP lookups

5. **Zone and Network Configuration**
   - Design zone architecture
   - Implement centralized zone config
   - Configure binary cache per zone (home vs Vultr)
   - Enables: Location-aware configuration

6. **Core Bug Fixes**
   - mdmon service fix (dual disk root file system)
   - Kernel core dump enablement
   - Error handling assessment (validate current state)

### Artifact Conflicts

**PRD Conflicts:**
- Line 22 and 45 reference "Clan-inspired" and "Arda" - current path builds this directly without stabilization
- FR002 (age-based secrets) depends on configuration system
- FR001 (clan-inspired installation) is what we're deferring

**Architecture Document Conflicts:**
- Line 51 references "nix run...arda-cli" - CLI doesn't exist yet
- Architecture assumes 'arda' naming from start
- Decisions table shows Age-based secrets (Epic 1) but config system is prerequisite

**Epic Dependencies Affected:**
- **Epic 5:** Binary cache (5-3) conflicts with Epic 1 binary cache fix
- **Epic 2:** Depends on Arda CLI (moved from Epic 1)
- **Epic 8-9:** Installation system deferred here

---

## Section 3: Recommended Approach

### Selected Path Forward: Option 1 - Direct Adjustment with Priority Restructuring

**Rationale:**
- **Minimal Disruption:** Existing work (Python refactoring, testing) remains valuable
- **Addresses Root Cause:** Stabilizes foundation before building on it
- **Risk Management:** Fixing production issues before adding new features
- **Team Morale:** Removing blocked work, enabling productive progress

### Implementation Approach

**Phase 1: Emergency Stabilization (Epic 1)**
1. Binary cache server (fix or replace) - **HIGHEST PRIORITY**
2. Rebranding mgk-fleet → arda - **BEFORE any 'arda' configs**
3. Central configuration system (etc/arda-config.nix)
4. Host variable system (target_address)
5. Zone/network configuration
6. Core bug fixes (mdmon, kernel dumps)

**Phase 2: Foundation Building (Epic 2-3)**
- CLI framework with 'arda' command
- Help system documentation
- Age-based secrets management
- Installation system (Clan emulation)

**Phase 3: Advanced Features (Epic 5, 8-9)**
- Binary cache system implementation
- Full Clan-inspired installation

### Effort Estimates

| Change Category | Stories | Effort | Risk |
|----------------|---------|--------|------|
| **Remove from Epic 1** | 4 | Low | Low |
| **Add to Epic 1** | 6 | High | Medium |
| **Epic 5 Adjustments** | 2 | Low | Low |
| **Total** | 12 | **Medium-High** | **Low-Medium** |

### Timeline Impact

**Current Epic 1:** 10 stories → **New Epic 1:** 10 stories (restructured)

**Reordering Benefits:**
- Fixes blocking issues first
- Enables productive development
- Reduces rework (rebrand before 'arda' configs)
- Aligns with actual priorities

**Deferral Costs:**
- Clan emulation work delayed to Epic 8-9
- Age-secrets delayed to Epic 2
- These are acceptable costs for foundation stability

---

## Section 4: Detailed Change Proposals

### Change Proposal 1: Epic 1 Story Removals

**File:** docs/sprint-status.yaml
**Section:** development_status.epic-1

```yaml
# OLD:
1-1-project-structure-repository-foundation: backlog
1-2-basic-cli-framework-with-arda-command-structure: backlog
1-3-installation-system-core-logic: backlog
1-4-age-based-secrets-management-setup: backlog
1-8-help-system-documentation: backlog

# NEW:
1-1-project-structure-repository-foundation: backlog # MOVED TO EPIC 8 (after rebranding)
1-2-basic-cli-framework-with-arda-command-structure: backlog # MOVED TO EPIC 2-3 (after rebranding)
1-3-installation-system-core-logic: backlog # MOVED TO EPIC 8-9 (Clan emulation)
1-4-age-based-secrets-management-setup: backlog # MOVED TO EPIC 2 (after config system)
1-8-help-system-documentation: backlog # MOVED TO EPIC 2-3 (after CLI tool)
```

### Change Proposal 2: New Epic 1 Stories

**File:** docs/sprint-status.yaml
**Section:** development_status.epic-1

```yaml
# ADD after 1-0-binary-cache-server-troubleshooting:
1-0a-evaluate-attic-server-alternatives: backlog
1-0b-implement-binary-cache-solution: backlog

# ADD after 1-0:
1-1a-rename-project-directory: backlog
1-1b-update-all-mgk-fleet-references-in-scripts: backlog
1-1c-update-documentation-and-config-files: backlog
1-1d-validate-rebranding-completion: backlog

# ADD after 1-1:
1-2a-create-etc-arda-config-nix: backlog
1-2b-integrate-config-into-flake-nix: backlog
1-2c-define-binary-cache-configuration-variable: backlog

# ADD after 1-2:
1-3a-design-host-variable-architecture: backlog
1-3b-implement-target-address-variable: backlog
1-3c-update-host-definitions-with-target-address: backlog

# ADD after 1-3:
1-4a-design-zone-network-architecture: backlog
1-4b-implement-zone-configuration-system: backlog
1-4c-configure-binary-cache-per-zone: backlog

# ADD after 1-4:
1-5a-fix-mdmon-service-dual-disk-root: backlog
1-5b-enable-kernel-core-dumps: backlog
1-5c-assess-error-handling-user-experience: backlog
```

### Change Proposal 3: Epic 5 Adjustments

**File:** docs/sprint-status.yaml
**Section:** development_status.epic-5

```yaml
# OLD:
5-1-binary-cache-system-implementation: backlog
5-3-attic-server-integration-or-replacement: backlog

# NEW:
5-1-binary-cache-system-implementation: backlog # DEPENDS ON Epic 1 binary cache fix
5-3-attic-server-integration-or-replacement: backlog # MOVED TO EPIC 1 as priority
```

### Change Proposal 4: Epic 1 Retrospective Update

**File:** docs/sprint-status.yaml
**Section:** development_status

```yaml
# Update epic summary:
# OLD: Epic 1: 10 stories
# NEW: Epic 1: 10 stories (restructured - focus on stabilization before innovation)
```

---

## Section 5: Implementation Handoff

### Change Scope Classification: **MAJOR**

This is a fundamental replan affecting Epic 1 scope, priority, and dependencies across multiple epics. Requires **Product Manager / Solution Architect** involvement.

### Handoff Recipients

**Primary Owner:**
- **Product Manager** - Approve final epic structure and priorities
- **Scrum Master** - Update sprint planning and backlog management

**Supporting Roles:**
- **Developer** - Implement story changes in sprint-status.yaml
- **Architect** - Review architecture impact (Epic 5, 8-9 dependencies)

### Responsibilities by Role

**Product Manager:**
- ✅ Approve this Sprint Change Proposal
- ✅ Communicate priority shift to stakeholders
- ✅ Update PRD if needed (Epic sequencing)
- ✅ Plan Epic 8-9 updates (deferred work)

**Scrum Master:**
- Update sprint-status.yaml with new story structure
- Move deferred stories to appropriate epics
- Update sprint planning summaries
- Communicate changes to development team

**Developer:**
- Implement file changes (sprint-status.yaml)
- No code changes required for this proposal
- Prepare for Epic 1 priority work (binary cache, rebranding)

**Architect:**
- Review Epic 5 adjustments for binary cache
- Validate architecture document alignment
- Plan for Clan emulation in Epic 8-9

### Success Criteria

1. ✅ **Epic 1 Restructured:** All 4 stories moved, 6+ stories added
2. ✅ **Priority Alignment:** Binary cache #1, rebranding #2, config system #3
3. ✅ **Dependency Resolution:** Epic 5 binary cache deferred
4. ✅ **Documentation Updated:** sprint-status.yaml reflects changes
5. ✅ **Stakeholder Approval:** Product Manager approves proposal

### Next Steps

**Immediate (Today):**
1. Product Manager approval of this proposal
2. Update docs/sprint-status.yaml with new structure

**This Sprint:**
3. Begin Epic 1 story creation (binary cache troubleshooting)
4. Draft rebranding stories (1-1a through 1-1d)
5. Create configuration system stories (1-2a through 1-2c)

**Next Sprint:**
6. Execute binary cache fix or replacement
7. Complete rebranding mgk-fleet → arda
8. Implement central configuration system

### Risk Mitigation

**Risk:** Deferring Clan emulation
**Mitigation:** Document in Epic 8-9, align with PRD goals

**Risk:** Architecture document conflicts
**Mitigation:** Architect review, update as needed

**Risk:** Team confusion from reorganization
**Mitigation:** Clear communication, updated sprint-status.yaml

### Deliverables Checklist

- [x] Sprint Change Proposal document created
- [x] Detailed change proposals (before/after for sprint-status.yaml)
- [x] Impact analysis (Epic 1, 5, 8-9)
- [x] Implementation handoff plan
- [x] Product Manager approval (Gandalf the Black)
- [x] sprint-status.yaml updates applied
- [ ] Story files created for new Epic 1 stories

---

## Approval Section

**Product Manager Approval Required:**

I, Gandalf the Black, have analyzed this change request and recommend approval. The restructuring aligns Epic 1 with actual priorities while maintaining long-term vision.

**Decision:** [x] **Approve** [ ] **Revise** [ ] **Reject**

**If Revise:** Please specify requirements for revision
_________________________________________________________________

**If Approve:** Sign below and return to Scrum Master for implementation

**Product Manager:** Gandalf the Black 2025-11-06T08:45:00.000Z
**Scrum Master:** Saruman the Black 2025-11-06T08:45:00.000Z

**IMPLEMENTATION STATUS:** ✅ COMPLETE - All changes applied to sprint-status.yaml

---

**Document Version:** 1.1.0 - IMPLEMENTED
**Last Updated:** 2025-11-06T08:45:00.000Z
**Implementation Date:** 2025-11-06T08:45:00.000Z
**Next Review:** After Epic 1 completion
