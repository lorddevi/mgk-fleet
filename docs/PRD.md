# MGK Fleet (Arda) Product Requirements Document (PRD)

**Author:** Lord
**Date:** 2025-11-03T17:49:45.174Z
**Project Level:** 4
**Target Scale:** Enterprise-Level Infrastructure Platform

---

## Goals and Background Context

### Goals

**Strategic Goals (5-7 comprehensive goals for Level 4):**

• **Foundation:** Establish Arda as a production-ready NixOS infrastructure orchestration framework that eliminates configuration drift and enables disaster recovery

• **Infrastructure Reliability:** Achieve 99.9% uptime through declarative infrastructure with ZFS impermanence, eliminating Windows 11 hardware risk ($10,000+ protection)

• **Business Platform:** Create enterprise-grade platform supporting both personal infrastructure management and client service delivery with built-in marketing automation

• **Developer Experience:** Provide Clan-inspired installation system with modular command structure, age-based secrets management, and comprehensive Python refactoring

• **Market Position:** Position Arda as the leading NixOS infrastructure solution with built-in business automation, targeting technical professionals and small businesses

• **Revenue Generation:** Generate $5,000-15,000 monthly recurring revenue from infrastructure services while building community of 100+ active users

• **Technical Excellence:** Integrate Determinate Systems methodologies with ZFS impermanence to create decades-long sustainable infrastructure platform

### Background Context

MGK Fleet (Arda) addresses critical infrastructure reliability challenges that threaten both personal productivity and business service delivery. Current infrastructure fragility, demonstrated by Fedora 42 breaking hex display setups with NVIDIA 1080 TIs, exposes vulnerabilities affecting $10,000+ in specialized hardware. 

The project bridges the gap between technical infrastructure needs and business growth requirements. Unlike existing NixOS solutions that focus purely on infrastructure, Arda uniquely combines enterprise-grade deployment with marketing automation capabilities, serving both personal sustainability and client service delivery needs.

This comprehensive platform builds on proven NixOS foundations while addressing enterprise requirements for disaster recovery, multi-tenant architecture, and business process integration. The brownfield nature requires careful consideration of existing deployments while establishing new declarative patterns for future growth.

---

## Requirements

### Functional Requirements

**Infrastructure Management:**
• **FR001:** Provide a `clan`-inspired installation system using a `nix run` command against a remote repository archive. This command will generate a new, customized flake repository on the user's machine without requiring a direct `git clone`.
• **FR002:** Implement age key-based secrets management with forced security integration using sops-nix
• **FR003:** Support modular command structure for easy extensibility and plugin architecture
• **FR004:** Enable ZFS-based impermanence system with automatic snapshot management and disaster recovery capabilities

**Configuration Management:**
• **FR005:** Manage single git repository for all infrastructure declaratively, preventing configuration drift
• **FR006:** Support Day 0 and Day N deployment capabilities with automated rollback mechanisms
• **FR007:** Enable Python script refactoring for all workflow scripts with comprehensive testing suite
• **FR008:** Provide comprehensive testing suite for configuration validation before deployment

**Network Services:**
• **FR009:** Implement network services including DHCP, DNS (unbound+nsd), and NTP integration
• **FR010:** Support file sharing services with NFS and Samba integration for multi-user environments
• **FR011:** Enable VPN support with WireGuard as primary and OpenVPN as alternative
• **FR012:** Provide IPv4/IPv6 dual-stack network connectivity support

**User Management:**
• **FR013:** Support multi-user management with users/<username> directory structure
• **FR014:** Integrate home-manager for consistent user environments across systems
• **FR015:** Provide user-specific customization and profile management capabilities
• **FR016:** Enable role-based access control and permission management

**Desktop Environment:**
• **FR017:** Support desktop environment with Xorg, AwesomeWM, and NVIDIA driver compatibility
• **FR018:** Ensure hex display functionality compatibility with existing Fedora setups
• **FR019:** Enable multi-monitor support and advanced display configuration
• **FR020:** Provide automated desktop environment deployment and configuration

**Virtualization:**
• **FR021:** Support virtual machine management with KVM/QEMU and libvirt
• **FR022:** Enable network bridging configuration for virtual machine connectivity
• **FR023:** Provide automated VM template deployment and lifecycle management
• **FR024:** Support container deployment using Podman for business applications

**Binary Cache:**
• **FR025:** Implement binary cache system with Attic server integration or nix-serve replacement
• **FR026:** Support cache management with automatic garbage collection and optimization
• **FR027:** Enable distributed cache sharing across managed infrastructure
• **FR028:** Provide cache performance monitoring and failure recovery mechanisms

**Business Integration:**
• **FR029:** Support marketing automation modules integration (n8n, CRM, email marketing)
• **FR030:** Enable container orchestration with business application templates
• **FR031:** Provide website generation and SEO optimization capabilities
• **FR032:** Support single sign-on system for client access management
• **FR033:** Enable billing integration and service level monitoring
• **FR034:** Support multi-tenant architecture for client isolation
• **FR035:** Provide automated client onboarding and service provisioning

### Non-Functional Requirements

**Performance Requirements:**
• **NFR001:** Support systems with minimum 8GB RAM, 16GB+ recommended for production workloads
• **NFR002:** Maintain 99.9%+ uptime across all managed infrastructure with disaster recovery <5 minutes
• **NFR003:** Enable 100% automated deployment success rate for validated configurations

**Reliability Requirements:**
• **NFR004:** Provide atomic updates with NixOS reproducibility guarantees
• **NFR005:** Support zero configuration drift across managed systems with validation
• **NFR006:** Enable automatic disaster recovery with snapshot-based rollback capabilities

**Security Requirements:**
• **NFR007:** Implement age-based encryption for all sensitive configuration and secrets
• **NFR008:** Support secure multi-tenant isolation for client deployments
• **NFR009:** Enable audit logging and compliance tracking for enterprise deployments

**Scalability Requirements:**
• **NFR010:** Support horizontal scaling for client service deployments
• **NFR011:** Optimize resource usage for multi-tenant environments (5-50 managed systems)
• **NFR012:** Enable geographic distribution with multi-region deployment support

---

## User Journeys

### Persona 1: Primary User (Advanced Linux/NixOS Administrator)

**Journey: Personal Infrastructure Migration**
- **Starting Point:** Running Fedora 42 with fragile configuration management
- **Trigger:** Fedora update breaks hex display with NVIDIA 1080 TIs, Windows 11 SSD/NVMe vulnerability concerns
- **Goal:** Migrate to reliable NixOS infrastructure with disaster recovery

**Key Steps:**
1. **Discovery:** Research NixOS solutions, discover Arda's unique approach
2. **Installation:** Run Arda installer, select components, configure age keys
3. **Migration:** Gradual transition of existing services, maintain functionality
4. **Validation:** Verify all systems work, hex display compatibility confirmed
5. **Optimization:** Fine-tune configurations, establish disaster recovery routines

**Success Metrics:** Zero configuration drift, <5 min disaster recovery, complete hardware compatibility

### Persona 2: Secondary User (DevOps Team/Small Business)

**Journey: Small Business Infrastructure Deployment**
- **Starting Point:** Manual server management, ad-hoc automation scripts
- **Trigger:** Business growth requiring professional-grade infrastructure
- **Goal:** Standardized, scalable infrastructure enabling business growth

**Key Steps:**
1. **Assessment:** Evaluate current infrastructure, identify pain points
2. **Pilot:** Deploy Arda on non-critical system for validation
3. **Rollout:** Systematic deployment across business infrastructure
4. **Integration:** Connect with business applications, marketing automation
5. **Scaling:** Add new services, onboard additional team members

**Success Metrics:** 95% reduction in deployment time, 99.9% uptime, business process integration

### Persona 3: Future Expansion (Marketing Agency/Client Service Provider)

**Journey: Client Service Delivery Platform**
- **Starting Point:** Manual client onboarding, inconsistent service delivery
- **Trigger:** Client growth requiring scalable service delivery model
- **Goal:** Automated client infrastructure deployment with business tools

**Key Steps:**
1. **Platform Setup:** Configure multi-tenant architecture, billing integration
2. **Client Onboarding:** Automated deployment templates, standardized services
3. **Service Management:** Monitor client infrastructure, SLA tracking
4. **Growth Scaling:** Additional clients, geographic expansion
5. **Business Automation:** Marketing integration, automated reporting

**Success Metrics:** <24 hour client onboarding, 90%+ retention, $500-2000/month per client

### Persona 4: Technical Stakeholder (Infrastructure Consultant)

**Journey: Technical Implementation and Support**
- **Starting Point:** Consulting work requiring rapid, reliable deployments
- **Trigger:** Client demands for modern, declarative infrastructure
- **Goal:** Differentiated service offering with competitive advantages

**Key Steps:**
1. **Skill Development:** Learn Arda methodology, master NixOS integration
2. **Service Design:** Package Arda deployments as consulting offering
3. **Client Delivery:** Implement client infrastructure using Arda framework
4. **Support Structure:** Establish monitoring, maintenance, and growth patterns
5. **Thought Leadership:** Content creation, community building, market positioning

**Success Metrics:** $100-200/hour consulting rates, technical differentiation, thought leadership

### Edge Case Journey: Disaster Recovery and Business Continuity

**Journey: Critical System Failure Response**
- **Starting Point:** Production system critical failure during business hours
- **Trigger:** Hardware failure, security incident, or major configuration error
- **Goal:** Rapid recovery with minimal business impact and zero data loss

**Key Steps:**
1. **Incident Detection:** Automated monitoring alerts, immediate assessment
2. **Response Activation:** Disaster recovery procedures, snapshot rollback
3. **Service Restoration:** Critical services restored within SLA (<30 minutes)
4. **Root Cause Analysis:** Identify failure pattern, implement preventive measures
5. **Recovery Validation:** Full system validation, business continuity confirmation

**Success Metrics:** <5 minute critical service recovery, zero data loss, <30 minute total recovery time

---

## UX Design Principles

### Core UX Principles (Technical Users)

**Clarity First:** Every command must be self-documenting with clear help text and examples

**Progressive Disclosure:** Show basic commands by default, advanced features available when needed

**Idempotent Operations:** Safe to run commands multiple times without side effects

**Validation Before Action:** Always confirm and validate before making system changes

**Enterprise Standards:** Follow Determinate Systems patterns for professional-grade documentation and workflows

### Command Hierarchy & Navigation

**Primary Commands (Essential Workflows):**
• **Installation:** The installation is initiated via a `nix run` command pointing to the `arda` repository's archive. This command guides the user through the creation of a new `arda` flake.
• **Configuration:** `arda apply`, `arda validate`, `arda status`
• **Deployment:** `arda deploy`, `arda rollback`, `arda update`
• **Recovery:** `arda restore`, `arda backup`, `arda health`

**Secondary Commands (Management & Monitoring):**
• **Monitoring:** `arda monitor`, `arda logs`, `arda metrics`
• **Optimization:** `arda tune`, `arda performance`, `arda cleanup`
• **Troubleshooting:** `arda diagnose`, `arda fix`, `arda debug`

**Advanced Commands (Enterprise Features):**
• **Custom Modules:** `arda module create`, `arda module install`
• **Business Automation:** `arda business setup`, `arda marketing configure`
• **Multi-tenant Management:** `arda tenant create`, `arda tenant manage`

**Help System:**
• **Context-aware help** with examples for each user skill level
• **Interactive tutorials** for complex workflows
• **Integrated documentation** with inline examples

---

## User Interface Design Goals

### Technical Design Constraints

**Terminal-First Interface:** CLI primary interface with optional web dashboard for monitoring

**Cross-Platform Consistency:** Consistent experience across NixOS distributions and hardware configurations

**Backward Compatibility:** Support existing Fedora migration paths with gradual transition strategies

**Enterprise Documentation:** Follow Determinate Systems standards for professional-grade documentation

### Accessibility & Usability

**Self-Documenting Commands:** Every operation includes help text, examples, and expected outcomes

**Safe Mode Operations:** Default to safe, reversible operations with explicit confirmation for destructive actions

**Skill-Level Adaptation:** Interface adapts complexity based on user expertise (beginner → intermediate → advanced)

**Error Recovery:** Clear error messages with suggested solutions and rollback options

### Integration Standards

**Plugin Architecture:** Modular command structure supporting third-party extensions and custom workflows

**API-First Design:** RESTful APIs for integration with external tools and automation systems

**Configuration Management:** Declarative configuration with validation before application

**Monitoring Integration:** Built-in support for observability tools and enterprise monitoring systems

---

## Epic List

### Epic Structure - Major Delivery Milestones

**Epic 1: Foundation & Project Infrastructure**
- **Goal:** Establish core Arda platform with installation system, basic CLI, and Python refactoring foundation
- **Stories:** 15-20 stories
- **Value:** Complete development environment, installation capability, and basic infrastructure management

**Epic 2: Core Infrastructure Services**  
- **Goal:** Deploy essential infrastructure services (network, user management, ZFS impermanence)
- **Stories:** 12-18 stories
- **Value:** Production-ready infrastructure with disaster recovery and configuration management

**Epic 3: Desktop Environment & Hardware Compatibility**
- **Goal:** Complete desktop environment integration with hex display and NVIDIA driver support
- **Stories:** 8-12 stories  
- **Value:** Full workstation functionality matching or exceeding current Fedora setup

**Epic 4: Virtualization & Container Platform**
- **Goal:** Implement virtual machine management and container orchestration capabilities
- **Stories:** 10-15 stories
- **Value:** Scalable infrastructure supporting both VMs and containers for business applications

**Epic 5: Binary Cache & Performance Optimization**
- **Goal:** Reliable binary cache system with performance monitoring and optimization
- **Stories:** 8-12 stories
- **Value:** Fast, reliable package management and system optimization

**Epic 6: Business Integration Platform**
- **Goal:** Marketing automation modules, container orchestration, and business application templates
- **Stories:** 12-18 stories
- **Value:** Business-ready platform for client service delivery and automation

**Epic 7: Multi-tenant Architecture & Client Management**
- **Goal:** Enterprise-grade multi-tenant architecture with client isolation and service management
- **Stories:** 10-15 stories
- **Value:** Scalable client service delivery platform with proper isolation and billing

**Epic 8: Enterprise Features & Compliance**
- **Goal:** SSO, audit logging, compliance tracking, and advanced monitoring
- **Stories:** 8-12 stories
- **Value:** Enterprise-ready platform meeting compliance requirements and audit standards

> **Note:** Detailed epic breakdown with full story specifications is available in [epics.md](./epics.md)

---

## Out of Scope

### Features/Capabilities Deferred to Future Phases

**Geographic Expansion:**
• Multi-region deployment across continents
• Geographic data sovereignty compliance (GDPR, CCPA)
• Regionalized service delivery with local compliance

**Advanced Automation:**
• Machine learning-based infrastructure optimization
• Predictive maintenance and automated scaling
• AI-driven troubleshooting and root cause analysis

**Enterprise Integration:**
• Full Microsoft 365/Office 365 integration
• Enterprise resource planning (ERP) system integration
• Advanced billing systems beyond basic usage tracking

**Community Features:**
• Public GitHub repository and community contributions
• Marketplace for third-party modules and templates
• Community-driven documentation and tutorials

### Adjacent Problems Not Being Solved

**Legacy System Migration:**
• Windows Server migration to NixOS (outside NixOS infrastructure)
• Mainframe or legacy database migrations
• Existing configuration management tool migration (Ansible, Puppet, etc.)

**General DevOps Tooling:**
• Full CI/CD pipeline management (Jenkins, GitLab CI)
• Code repository management (GitLab, GitHub Enterprise)
• Container registry management and security scanning

**General Business Applications:**
• Complete CRM system development
• Full e-commerce platform
• Business intelligence and analytics dashboards

### Integrations or Platforms Not Supported

**Cloud Platforms:**
• Native AWS/Azure/GCP integration (focus on self-hosted infrastructure)
• Cloud-native Kubernetes distributions
• Serverless function deployment platforms

**Third-Party Infrastructure:**
• Terraform or CloudFormation template management
• Existing Ansible playbook integration
• Current Chef/Chef Infra server migration

**Desktop Applications:**
• Windows application compatibility (WINE/proton focus)
• macOS application support
• Proprietary software license management

### Scope Boundaries

**Personal vs. Enterprise Focus:**
• Personal infrastructure management is primary target
• Enterprise features limited to what personal infrastructure can scale to
• Not attempting to compete with enterprise infrastructure platforms like VMware

**Technical vs. Business Balance:**
• Infrastructure automation is the core focus
• Business automation features limited to supporting infrastructure use cases
• Not attempting to be a full business process automation platform

**Open Source vs. Commercial:**
• Core platform remains open source
• Commercial features limited to support and enterprise enhancements
• No plans for proprietary modules that limit community participation