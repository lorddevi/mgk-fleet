# MGK Fleet (Arda) CLI UX Design Specification

**Created on:** 2025-11-03T18:10:32.126Z  
**Author:** BMad Product Manager  
**Project Level:** 4 - Enterprise-Level Infrastructure Platform  
**Platform:** CLI-based with optional web dashboard  

---

## Executive Summary

MGK Fleet (Arda) is a CLI-based NixOS infrastructure orchestration framework designed for technical professionals, DevOps teams, and infrastructure consultants. The primary interface is terminal-focused with progressive disclosure patterns that adapt to user expertise levels. The UX design emphasizes reliability, safety, and empowerment for infrastructure management tasks.

---

## 1. CLI Command System Architecture

### 1.1 Command Hierarchy Design

**Primary Commands (Essential Workflows):**
```bash
# Installation is initiated via a `nix run` command pointing to the `arda` repository's archive.
# This command guides the user through the creation of a new `arda` flake.
arda apply        # Deploy configuration
arda validate     # Configuration validation
arda status       # System health check
arda deploy       # Production deployment
arda rollback     # Emergency rollback
arda update       # System updates
arda restore      # Disaster recovery
arda backup       # Backup operations
arda health       # Health monitoring
```

**Secondary Commands (Management & Monitoring):**
```bash
arda monitor      # Real-time monitoring
arda logs         # Log aggregation
arda metrics      # Performance metrics
arda tune         # Performance optimization
arda performance  # Resource analysis
arda cleanup      # System maintenance
arda diagnose     # Troubleshooting tools
arda fix          # Automated fixes
arda debug        # Debug mode
```

**Advanced Commands (Enterprise Features):**
```bash
arda module create      # Custom module creation
arda module install     # Module management
arda business setup     # Business automation
arda marketing configure # Marketing integration
arda tenant create      # Multi-tenant setup
arda tenant manage      # Tenant management
```

### 1.2 Command Structure Principles

- **Consistent Verb-Noun Pattern**: All commands follow `arda <action> <target>` structure
- **Logical Grouping**: Commands grouped by workflow stage and complexity
- **Progressive Disclosure**: Advanced commands hidden until needed
- **Self-Documenting**: Every command provides contextual help

---

## 2. Terminal UX Patterns

### 2.1 Progressive Disclosure System

**Skill Level Adaptation:**
- **Beginner Mode**: Shows basic commands with guided workflows
- **Intermediate Mode**: Full command set with examples
- **Expert Mode**: Advanced flags, scripting integration, batch operations

**Command Visibility Rules:**
```bash
# Default view (Beginner)
arda [command]

# Intermediate view (--help shows more)
arda [command] --help

# Expert view (--advanced shows all options)
arda [command] --advanced
```

### 2.2 Help System Architecture

**Multi-Level Help System:**
1. **Quick Help**: `arda command` → Basic usage and examples
2. **Detailed Help**: `arda command --help` → Full documentation with scenarios
3. **Interactive Help**: `arda command --interactive` → Guided workflow with prompts
4. **Expert Help**: `arda command --advanced` → All options, flags, and technical details

**Help Content Structure:**
```bash
NAME
    arda configure - Configure system components

SYNOPSIS
    arda configure [OPTIONS] COMPONENT...

DESCRIPTION
    Configure specified components with safe defaults.
    
    COMPONENT can be:
    - network    : Network configuration
    - storage    : ZFS and storage setup
    - users      : User management
    - services   : System services
    - desktop    : Desktop environment
    
EXAMPLES
    arda configure network
    arda configure network users --dry-run
    arda configure all --interactive

OPTIONS
    --dry-run    Show changes without applying
    --interactive Guided configuration with prompts
    --validate   Validate configuration before apply
    --backup     Create backup before changes
```

---

## 3. Validation & Safety Patterns

### 3.1 Pre-Action Validation

**Validation Pipeline:**
```bash
arda apply --dry-run           # Review planned changes
arda validate --comprehensive  # Full system validation
arda apply --confirm           # Explicit confirmation required
```

**Safety Confirmation Levels:**
- **Info Actions** (status, logs): No confirmation needed
- **Safe Actions** (validate, dry-run): Optional confirmation
- **Destructive Actions** (delete, rollback): Required confirmation
- **Critical Actions** (system changes): Double confirmation with details

### 3.2 Idempotent Operation Design

**Safe Re-execution:**
- All commands can be run multiple times safely
- State detection prevents redundant operations
- Clear messaging for "already configured" scenarios
- Rollback capability for all configuration changes

---

## 4. Error Handling & Recovery

### 4.1 Error Classification System

**Error Severity Levels:**
- **INFO**: Informational messages, no action needed
- **WARNING**: Potential issues, recommend review
- **ERROR**: Operation failed, retry or fix required
- **CRITICAL**: System integrity at risk, immediate attention

**Error Message Structure:**
```bash
[ERROR] Configuration validation failed

Component: network
Severity: ERROR
Code: NET-VAL-001

Issue: Invalid DNS configuration detected
Details: DNS server 8.8.8.8 not reachable from this network

Suggested Actions:
  1. Check network connectivity
  2. Verify DNS server availability
  3. Update DNS configuration with: arda configure network --fix-dns

For more help: arda diagnose network --error NET-VAL-001
```

### 4.2 Recovery Patterns

**Automated Recovery:**
```bash
arda fix --auto           # Attempt automatic fixes
arda fix --interactive    # Guided repair process
arda rollback --safe      # Rollback to last known good state
```

---

## 5. Terminal Color System

### 5.1 Color Theme Framework

**Primary Color Palette:**
- **Success/Healthy**: Green (#00FF00, #22C55E)
- **Warning**: Yellow (#FBBF24, #F59E0B)
- **Error/Critical**: Red (#EF4444, #DC2626)
- **Info**: Blue (#3B82F6, #2563EB)
- **Neutral**: Gray scale (#6B7280, #9CA3AF, #D1D5DB)

**Semantic Color Usage:**
```bash
# Status indicators
arda status

System Health: ✓ HEALTHY     [GREEN]
Last Backup:   ✓ 2 hours ago [BLUE]
Updates:       ⚠ Available    [YELLOW]
Disk Space:    ✗ Critical     [RED]

# Progress indicators
arda apply

[■■■■■■■■■■□□] 80% Configuring services...
[SUCCESS] Configuration applied successfully
```

### 5.2 Accessibility in Terminal

**High Contrast Support:**
- Alternative color schemes for colorblind users
- Bold text indicators for color-dependent information
- Unicode symbols that work across terminals
- Configurable color intensity levels

---

## 6. User Journey Flows

### 6.1 New User Onboarding

**Journey: First-Time Installation**
```bash
# Step 1: Discovery
arda --help                    # See available commands
nix run "https://git.arda.lol/arda/arda-core/archive/main.tar.gz#arda-cli" --refresh -- flakes create # Start guided installation

# Step 2: Component Selection (handled by the nix run command)
# The `nix run` command will guide the user through selecting components and initial configuration.

# Step 3: Configuration (handled by the nix run command)
# The `nix run` command will guide the user through configuring selected components.

# Step 4: Validation
arda validate --comprehensive  # Validate configuration

# Step 5: Deployment
arda apply --dry-run          # Review changes
arda apply --confirm          # Apply configuration
```

### 6.2 Expert User Workflows

**Journey: Production Deployment**
```bash
# Advanced user can use batch operations
arda apply --batch \
  --components network,storage,services \
  --validate \
  --backup \
  --monitor \
  --parallel
```

### 6.3 Emergency Response Flow

**Journey: Disaster Recovery**
```bash
# Rapid response sequence
arda health                    # Assess system status
arda diagnose --comprehensive  # Identify issues  
arda rollback --latest         # Rollback to known good state
arda restore --automated       # Restore from backup
arda validate --critical       # Verify recovery
```

---

## 7. CLI Interaction Patterns

### 7.1 Command Completion

**Intelligent Autocompletion:**
```bash
arda c<TAB>           # Shows: configure
arda configure <TAB>  # Shows: network, storage, users, services, desktop
arda configure net<TAB>  # Completes: network
```

### 7.2 Batch Operations

**Multi-Target Operations:**
```bash
arda validate --all-hosts              # Validate all managed hosts
arda configure --batch --components *. # Configure all components
arda backup --scheduled --retention 30 # Automated backup policy
```

### 7.3 Output Formatting

**Adaptive Output Modes:**
```bash
arda status --format json              # Machine-readable
arda status --format table             # Human-readable table
arda status --format brief             # Summary view
arda status --format detailed          # Comprehensive view
```

---

## 8. Integration Patterns

### 8.1 Scripting Integration

**Developer-Friendly Features:**
```bash
# Exit codes for scripting
0 = Success
1 = Warning (non-critical issues)
2 = Error (operation failed)
3 = Critical (system integrity issues)

# JSON output for automation
arda validate --format json --quiet

{"status": "failed", "errors": [...], "timestamp": "..."}
```

### 8.2 External Tool Integration

**Standard Interfaces:**
- **Configuration Files**: Human-readable YAML/JSON
- **API Endpoints**: RESTful API for web dashboard
- **Logging**: Structured logs compatible with common log aggregation
- **Monitoring**: Metrics export in Prometheus/OpenMetrics format

---

## 9. Responsive CLI Design

### 9.1 Terminal Adaptability

**Dynamic Layout Adjustment:**
- Auto-detect terminal width and adjust table columns
- Wrap long outputs intelligently
- Collapse secondary information when space is limited
- Prioritize critical information in narrow terminals

### 9.2 Mobile/Tablet Terminal Support

**Touch-Optimized Patterns:**
- Large touch targets for command selection
- Swipe gestures for command history
- Voice command integration for hands-free operation
- Simplified command structure for small screens

---

## 10. Implementation Guidelines

### 10.1 Technical Requirements

**Performance Standards:**
- Command execution < 2 seconds for basic operations
- Help system loading < 500ms
- Progress updates every 100ms for long operations
- Memory usage < 50MB for CLI tool

**Compatibility Requirements:**
- Support for terminals with 80+ column width
- Unicode character support
- Color capability detection and graceful degradation
- Cross-platform compatibility (Linux, macOS, WSL)

### 10.2 Developer Experience

**Plugin Architecture Support:**
- Custom command registration
- Plugin-specific help integration
- Consistent error handling across plugins
- Version compatibility checking

---

## Appendix

### A. Command Reference Template

All commands follow this standardized template:
```bash
COMMAND [OPTIONS] ARGUMENTS

DESCRIPTION: What the command does
ARGUMENTS: Required and optional parameters
OPTIONS: Flags and their purposes
EXAMPLES: Common usage scenarios
EXIT CODES: 0=success, 1=warning, 2=error, 3=critical
```

### B. Help System Documentation

**Help Content Standards:**
- Clear, concise descriptions
- Real-world examples
- Cross-references to related commands
- Troubleshooting guidance
- Links to detailed documentation

### C. Error Message Standards

**Error Message Format:**
- Clear problem description
- Specific error code for reference
- Suggested resolution steps
- Command for getting help
- Log file locations if applicable

---

**Next Steps:**
- Detailed command specifications for each CLI command
- Interactive tutorial system design
- Advanced scripting integration patterns
- Web dashboard design for monitoring interface

---

*This UX Design Specification was created through collaborative design facilitation for CLI-based infrastructure management, focusing on terminal UX patterns that empower technical users while maintaining safety and reliability.*