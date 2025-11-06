# MGK Fleet Brainstorming Session Results

**Date:** 2025-11-02  
**Agent:** Business Analyst (bmad-bmm-analyst)  
**Project:** mgk-fleet (Level 4 brownfield)  
**Session Focus:** Architecture evolution and implementation planning  

## Executive Summary

This brainstorming session captured and organized extensive ideas for the mgk-fleet infrastructure management project. The session revealed a comprehensive vision for a NixOS-based infrastructure management tool with impermanent infrastructure, emphasizing business goals of replacing Fedora across the fleet, business automation capabilities, and providing services to clients.

**Key Outcomes:**
- Organized ideas into 3 timeframes (Immediate, Near-term, Future)
- Identified critical technical debt requiring immediate attention
- Created 8-week implementation roadmap
- Established foundation for systematic improvement

## Current Project State

### ✅ Completed Features
- **Impermanent Infrastructure System**: ZFS-based ephemeral root with golden image approach
- **Day 0 Deployment**: `nixos-anywhere` + `disko` integration tested on bare metal and VMs
- **Attic Binary Cache**: MVP implementation with JWT key generation and fleet integration
- **Virtual Machine Management**: Initial VM testing infrastructure with bash and nushell scripts
- **Basic Documentation**: Comprehensive project documentation from previous workflow

### ⚠️ Current Issues Requiring Immediate Attention
- **Attic Server Errors**: Large cache pushes cause server failures and recovery issues
- **Script Language Friction**: Mixed bash/nushell codebase with LLM coding difficulties
- **Hardcoded Configuration**: IPs, users, and other parameters scattered throughout
- **Missing XDG Compliance**: Nix artifacts in non-standard locations
- **Bootstrap Failures**: Attic server not ready on first boot

## Organized Ideas by Timeframe

### 🚨 IMMEDIATE PRIORITIES (MVP Stabilization)

#### Priority 1: Script Refactoring (Highest)
**Problem:** Mixed bash/nushell codebase causing development friction
**Solution:** Convert all workflow scripts to Python
**Approach:**
1. Create `py-bin` directory structure
2. Refactor `explore-config` to Python (foundation script)
3. Convert highest-impact scripts first (day0-deploy, test-build)
4. Maintain backward compatibility during transition
5. Eventually replace `bin` and `nu-bin` directories

#### Priority 2: Attic Server Critical Fixes
**Problem:** Large cache pushes cause server errors and failures
**Solution:** Implement PostgreSQL and S3/Minio support
**Approach:**
1. Create `modules/nixos/profiles/services/postgresql-server.nix`
2. Integrate PostgreSQL with attic-server module
3. Implement S3/Minio support for cache storage
4. Fix bootstrap service for reliable first-boot initialization
5. Performance testing and optimization

#### Priority 3: Core Configuration Fixes
**Problem:** Various configuration issues affecting system stability
**Solution:** Systematic configuration hardening
**Items:**
- Enable Nix XDG directories support
- Configure hostname/FQDN system with zone management
- Set sudoers for NOPASSWD
- Enable kernel crash dump module
- Switch from nixos-unstable to stable

### 🔧 NEAR-TERM FEATURES (Enhanced MVP)

#### Infrastructure Improvements
- **Sanoid**: ZFS snapshotting system implementation
- **Enhanced VM Management**: KVM/QEMU support, better VirtualBox integration
- **SSH Key Management**: Centralized public key distribution system
- **Custom Installer ISOs**: Enhanced deployment automation

#### Developer Experience
- **Home-manager Integration**: Shell environment bootstrap
- **Enhanced Dev Shell**: Improved `nix develop` experience
- **Central CLI Command**: clan-inspired main entry point

### 🚀 FUTURE VISION (Architecture Evolution)

#### Advanced Infrastructure
- **Comprehensive Test Suite**: Automated validation of all features
- **Wireguard Networking**: Zone-based network management
- **User Data Persistence**: Sync/file system strategies
- **Professional Service Offering**: Client-ready infrastructure management

#### Clan-Inspired Architecture
- **Installation System**: Similar to `nix run clan-cli#clan`
- **Centralized CLI**: Main command structure for all operations
- **Modular Configuration**: Templates and configuration management
- **Business Model**: Infrastructure management as service offering

## Detailed Implementation Plan (8 Weeks)

### **Phase 1: Foundation Stabilization (Weeks 1-2)**

**Week 1 - Infrastructure Setup:**
- Day 1: Create `py-bin` directory structure and Python package foundation
- Day 2-3: Refactor `explore-config` to Python, maintain CLI compatibility
- Day 4-7: Begin systematic script conversion (day0-deploy, test-build)

**Week 2 - Attic Server Fixes:**
- Day 8-10: Diagnose Attic server large cache push errors
- Day 11-14: Implement PostgreSQL support and test performance

### **Phase 2: Configuration Hardening (Weeks 3-4)**

**Week 3 - Core Systems:**
- Day 15-16: Enable Nix XDG directories with migration strategy
- Day 17-19: Implement hostname/FQDN system with zone management
- Day 20-21: Configure NOPASSWD sudo and kernel crash dumps

**Week 4 - S3 Integration:**
- Day 22-25: Implement S3/Minio integration for Attic
- Day 26-28: Fix Attic bootstrap issues and test end-to-end deployment

### **Phase 3: Advanced Infrastructure (Weeks 5-6)**

**Week 5 - Secrets & Configuration:**
- Day 29-30: Implement basic sops-nix foundation and central configuration
- Day 31-35: Begin automated test suite development

**Week 6 - Foundation Features:**
- Day 36-40: Developer experience improvements and shell environment

## Critical Technical Decisions

### **Script Language Choice: Python over Nushell**
**Rationale:**
- Better LLM code generation quality
- More robust error handling and data management
- Extensive documentation and community support
- Maintainability for long-term project growth

### **Attic vs Nix-Serve Decision**
**Current Approach:** Fix Attic with PostgreSQL and S3 support
**Fallback:** Consider migration to nix-serve if issues persist
**Criteria:** Reliability and stability outweigh feature complexity

### **Configuration Management Strategy**
**Centralized Approach:**
- Create `etc/` directory for global configurations
- Define zones, users, and network settings centrally
- Maintain host-specific overrides
- Enable template-based host configuration

## Key Insights and Learnings

### **From Clan Project Analysis**
- **Installation Workflow**: `nix run` approach for project setup
- **CLI Structure**: Central command with modular subcommands
- **Configuration Management**: Roles, features, and services pattern
- **Secrets Integration**: Age keys with sops-nix foundation

### **Development Philosophy**
- **DRY Principles**: Avoid repetition across scripts and configurations
- **Declarative Configuration**: Everything as code approach
- **Testing Integration**: Validation built into service modules
- **Modular Architecture**: Reusable components and profiles

## Risk Assessment

### **High Risk Items**
1. **Attic Server Stability**: Blocking binary cache reliability
2. **Script Refactoring Complexity**: Maintaining functionality during transition
3. **Configuration Hardening**: Potential breaking changes to existing deployments

### **Medium Risk Items**
1. **PostgreSQL Integration**: Additional complexity to Attic setup
2. **XDG Migration**: Risk of breaking existing user workflows
3. **Testing Development**: Complex end-to-end validation requirements

### **Mitigation Strategies**
- Comprehensive testing at each phase
- Backward compatibility maintenance during transitions
- Rollback procedures for critical infrastructure changes
- Incremental deployment and validation

## Recommendations

### **Immediate Actions**
1. **Start with `py-bin` creation** - This unlocks all other improvements
2. **Focus on Attic diagnostics** - Understand root cause before implementing fixes
3. **Create central configuration structure** - Foundation for eliminating hardcoded values

### **Success Metrics**
- All workflow scripts converted to Python with maintained functionality
- Attic server handles large cache pushes without errors
- Zero manual intervention required for fresh deployments
- Automated test suite validates all key features

### **Future Considerations**
- Explore clan-inspired architecture after stabilization
- Consider business service offering potential
- Plan for scaling to client environments
- Maintain focus on long-term maintainability

## Next Steps

1. **Begin Phase 1 implementation** with `py-bin` directory creation
2. **Conduct detailed Attic server error analysis**
3. **Design central configuration file structure**
4. **Create detailed technical specifications** for highest priority tasks

This plan provides a systematic approach to transforming mgk-fleet from a proof-of-concept to a robust, maintainable infrastructure management tool while building toward the long-term vision inspired by the clan project.