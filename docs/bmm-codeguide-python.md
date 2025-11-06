# Python Code Style Guide for MGK Fleet

**Target Audience:** LLMs and developers writing Python code for the MGK Fleet project

**Version:** 2.0
**Last Updated:** 2025-11-06

---

## Table of Contents

1. [Overview](#overview)
2. [Type Checking & Linting](#type-checking--linting)
3. [Click Framework Usage](#click-framework-usage)
4. [UWU Output System](#uwu-output-system)
5. [File Organization](#file-organization)
6. [Code Structure](#code-structure)
7. [Testing Requirements](#testing-requirements)
8. [Error Handling](#error-handling)
9. [Command-Line Interface Standards](#command-line-interface-standards)
10. [Documentation Standards](#documentation-standards)
11. [Common Patterns](#common-patterns)
12. [Examples](#examples)

---

## Overview

This project uses **Python 3.13+** with a focus on:
- **Strict type safety** via mypy
- **CLI framework** via Click
- **User-friendly output** via UWU module
- **Comprehensive testing** via pytest
- **Zero-tolerance for type errors**

---

## Type Checking & Linting

### Mandatory: mypy --strict

All Python code **MUST** pass `mypy --strict` with **zero errors**.

```bash
# From the py-bin directory
python3 -m mypy --strict <script-name>
```

**mypy strict mode settings enforced:**
- `disallow_untyped_calls` - No calls without type annotations
- `disallow_untyped_defs` - No functions without type signatures
- `no_implicit_optional` - Optional must be explicit: `str | None` not `str?`
- All other strict flags enabled

**Running mypy on multiple files:**
```bash
# Each file separately (recommended)
python3 -m mypy --strict script-name

# NOT this way (module name conflicts)
mypy --strict script1 script2 script3
```

### Type Annotations - Required Everywhere

**Function signatures MUST have type hints:**

```python
# ✅ CORRECT
def process_hosts(hosts: List[str], verbose: bool) -> bool:
    """Process a list of hostnames."""
    pass

# ✅ CORRECT with None
def find_host(hostname: str | None) -> Path | None:
    """Find a host directory."""
    pass

# ❌ WRONG - No type hints
def process_hosts(hosts, verbose):
    pass
```

**Variable annotations recommended:**
```python
# ✅ GOOD
hosts: List[str] = []
machine_id: str = generate_id()

# Also acceptable (Python 3.6+)
hosts = []  # Type inferred
```

---

## Click Framework Usage

All CLI scripts use the **Click framework** with specific patterns.

### 1. Command Definition

**Always use `context_settings` for help options:**

```python
@click.command(context_settings=dict(help_option_names=["-h", "--help"]))
@click.argument("hostname", required=False)
@click.option(
    "-v",
    "--verbose",
    is_flag=True,
    help="Show verbose output"
)
def main(hostname: str | None, verbose: bool) -> None:
    """Script description here."""
    pass
```

### 2. Help System Behavior

**CRITICAL: Scripts show help when run without required arguments:**

```python
def main(hostname: str | None, ...) -> None:
    """Description of what the script does."""
    # If no hostname provided, show help
    if hostname is None:
        click.echo(click.get_current_context().get_help())
        ctx = click.get_current_context()
        ctx.exit()
    # ... rest of logic
```

### 3. Option Patterns

**All options MUST have both short and long forms:**

```python
# ✅ CORRECT
@click.option("-v", "--verbose", is_flag=True, help="Enable verbose mode")
@click.option("-f", "--force", is_flag=True, help="Force operation")
@click.option("-x", "--exclude", multiple=True, help="Exclude pattern")

# ❌ WRONG - Missing short form
@click.option("--verbose", is_flag=True, help="Enable verbose mode")
```

**Common option patterns:**

```python
# Flag options
@click.option("-v", "--verbose", is_flag=True, help="Verbose output")
@click.option("-s", "--silent", is_flag=True, help="Silent mode")

# Count options (multiple -v allowed)
@click.option("-v", "--verbose", count=True, help="Increase verbosity")

# Multiple values
@click.option("-x", "--exclude", multiple=True, help="Exclude patterns")

# Boolean with default
@click.option("-e", "--enabled/--disabled", default=True, help="Enable/disable")
```

### 4. Option Help Text Standards

**Keep help text concise but descriptive:**

```python
# ✅ GOOD
@click.option("-v", "--verbose", is_flag=True, help="Show detailed output")
@click.option("-f", "--force", is_flag=True, help="Overwrite without confirmation")

# ❌ BAD - Too verbose
@click.option("-v", "--verbose", is_flag=True, help="This flag enables verbose mode which will show more detailed output about what the script is doing")
```

---

## UWU Output System

The **UWU module** (`lib/python/uwu/uwu.py`) is used for all user-facing output (status messages, progress, errors, warnings).

### When to Use UWU vs click.echo

**Use UWU for:**
- Status messages during script execution
- Progress indicators
- Error messages (level 1)
- Warning messages (level 0) ⚠️
- Info messages (level 2)
- Debug information (level 3)
- Any user-facing feedback

**Use click.echo for:**
- `--help` output (handled automatically by Click)
- Raw data output (when `--quiet` or `--raw` flags are used)

### UWU Functions

```python
import uwu

# WARNING messages (level 0) - goes to stderr, ⚠️ emoji, yellow color
uwu.warn("This action will modify system configuration")

# Error messages (level 1) - goes to stderr, ❌ emoji, red color
uwu.error("Configuration file not found")

# Info messages (level 2) - goes to stdout, 👾 emoji, cyan color
uwu.info("Processing 5 hosts...")

# Debug messages (level 3) - only shown with verbose mode, 🐛 emoji, green color
uwu.debug("Checking directory existence")

# Set verbosity
uwu.set_verbose_level_3()   # Show all messages
uwu.set_silent()            # Show only warnings and errors
uwu.set_verbosity(2)        # Set specific level (0-3)
```

**IMPORTANT LESSONS LEARNED:**
- Always use `uwu.warn()` for warnings, not `uwu.error()` - they have different severity levels
- Warnings (level 0) are shown even in silent mode
- Errors (level 1) are the minimum level for failure conditions
- Info (level 2) is the default verbosity level
- Debug (level 3) is only for verbose mode

### UWU Usage Pattern

```python
def main(verbose: bool, silent: bool) -> None:
    # Set verbosity first
    if silent:
        uwu.set_silent()
    elif verbose:
        uwu.set_verbose_level_3()

    # Then use UWU for all output
    uwu.info("Starting process...")
    uwu.debug("Processing data...")

    try:
        result = process()
        uwu.info(f"Successfully processed {result} items")
    except Exception as e:
        uwu.error(f"Failed to process: {e}")
        sys.exit(1)
```

---

## File Organization

### Script Location

**All Python scripts are in the `bin/` directory:**

```
bin/
├── attic-push              # Executable script
├── attic-fetch-client-keys # Executable script
├── day0-deploy             # Executable script
├── explore-config          # Executable script
├── gen-machine-id          # Executable script
├── list-hosts              # Executable script
├── test-build              # Executable script
├── vbox-admin              # Executable script
└── tests/                  # Test directory
    ├── test_attic_push.py
    ├── test_attic_fetch_client_keys.py
    ├── test_day0_deploy.py
    ├── test_explore_config.py
    ├── test_gen_machine_id.py
    ├── test_list_hosts.py
    ├── test_test_build.py
    ├── test_vbox_admin.py
    └── conftest.py         # Pytest configuration

lib/python/uwu/
└── uwu.py                 # Shared output module (imported by scripts)
```

### Executable Scripts

**Make scripts executable:**

```bash
chmod +x bin/*
chmod +x bin/tests/*
```

**Shebang line (required):**

```python
#!/usr/bin/env python3
"""Script description."""
# ... code ...
```

**Importing UWU Module:**

```python
# Since uwu.py is in lib/python/uwu/, scripts can import it directly
import uwu
```

**Conftest.py for Test Path Configuration:**

Tests need this file to set up the Python path:

```python
# bin/tests/conftest.py
import sys
from pathlib import Path

# Add bin parent directory to path so scripts can import uwu
bin_dir = Path(__file__).parent.parent
sys.path.insert(0, str(bin_dir))
```

---

## Code Structure

### Module Organization

**Standard structure for scripts:**

```python
#!/usr/bin/env python3
"""Module docstring - brief description of what this script does."""

imports
from typing import imports

# Helper functions (no Click decorators)
def validate_input(value: str) -> bool:
    """Validate input with docstring."""
    pass

def process_data(data: str) -> str:
    """Process data with docstring."""
    pass

# Click command
@click.command(context_settings=dict(help_option_names=["-h", "--help"]))
@click.argument("name", required=False)
@click.option("-v", "--verbose", is_flag=True, help="Verbose output")
def main(name: str | None, verbose: bool) -> None:
    """Script purpose and usage."""
    # Help check
    if name is None:
        click.echo(click.get_current_context().get_help())
        ctx.exit()

    # Validation
    if not validate_input(name):
        uwu.error("Invalid input")
        sys.exit(1)

    # Verbosity setup
    if verbose:
        uwu.set_verbose_level_3()

    # Main logic
    result = process_data(name)
    uwu.info(f"Result: {result}")

if __name__ == "__main__":
    main()
```

### Helper Functions

**Extract logic into testable functions:**

```python
# ✅ GOOD - Testable functions
def validate_hostname(hostname: str) -> bool:
    """Check if hostname is valid."""
    if not hostname:
        return False
    return all(c.isalnum() or c in "-_" for c in hostname)

def generate_machine_id() -> str:
    """Generate a machine ID."""
    from uuid import uuid4
    return str(uuid4()).replace("-", "")

def save_machine_id(path: Path, data: str) -> None:
    """Save machine ID to file."""
    path.write_text(data + "\n")
```

---

## Testing Requirements

### Test Framework: pytest

**All code MUST have comprehensive tests.**

### Test Location

**Tests in `bin/tests/`, one file per script:**

```
bin/tests/
├── test_attic_push.py          # Tests for attic-push
├── test_attic_fetch_client_keys.py  # Tests for attic-fetch-client-keys
├── test_day0_deploy.py         # Tests for day0-deploy
├── test_explore_config.py      # Tests for explore-config
├── test_gen_machine_id.py      # Tests for gen-machine-id
├── test_list_hosts.py          # Tests for list-hosts
├── test_test_build.py          # Tests for test-build
├── test_vbox_admin.py          # Tests for vbox-admin
└── conftest.py                 # Pytest path configuration
```

### Testing Pattern: Subprocess Testing

**Test scripts by running them as subprocesses:**

```python
import subprocess
from pathlib import Path

def test_script_help() -> None:
    """Test that --help works."""
    script_path = Path(__file__).parent.parent.parent / "bin" / "script-name"
    result = subprocess.run(
        ["python", str(script_path), "--help"],
        capture_output=True,
        text=True,
        timeout=5
    )
    assert result.returncode == 0
    assert "Usage:" in result.stdout
    assert "Description" in result.stdout

def test_script_with_arguments() -> None:
    """Test script functionality."""
    script_path = Path(__file__).parent.parent.parent / "bin" / "script-name"
    result = subprocess.run(
        ["python", str(script_path), "test-arg"],
        capture_output=True,
        text=True,
        timeout=5
    )
    assert result.returncode == 0
    assert "Success" in result.stdout
```

**CRITICAL LESSONS LEARNED:**
- All test functions MUST have `-> None` return type annotation (for mypy --strict)
- Use `Path(__file__).parent.parent.parent` to reach repository root from tests
- Always set a timeout (e.g., `timeout=5`) to prevent hanging tests
- Click-based scripts exit with code 0 when showing help (not an error)
- Path: `tests/file.py` → parent (tests/) → parent (bin/) → parent (project root)

### Test Coverage Requirements

**Test all script features:**

1. ✅ Script exists and is executable
2. ✅ `--help` works
3. ✅ No arguments shows help
4. ✅ Valid arguments work
5. ✅ Invalid arguments fail gracefully
6. ✅ Error messages are clear
7. ✅ All options tested (both short and long forms)
8. ✅ Edge cases covered

**Example comprehensive test:**

```python
def test_script_all_options():
    """Test all command-line options."""
    script_path = Path(__file__).parent.parent / "script"

    # Test --verbose
    result = subprocess.run(
        ["python", str(script_path), "--verbose", "arg"],
        capture_output=True,
        text=True
    )
    assert result.returncode == 0
    assert "verbose" in result.stdout.lower()

    # Test --quiet
    result = subprocess.run(
        ["python", str(script_path), "--quiet", "arg"],
        capture_output=True,
        text=True
    )
    assert result.returncode == 0

    # Test --force
    result = subprocess.run(
        ["python", str(script_path), "--force", "arg"],
        capture_output=True,
        text=True
    )
    assert result.returncode == 0
```

### Running Tests

```bash
# Run all tests
python3 -m pytest tests/ -v

# Run specific test file
python3 -m pytest tests/test_gen_machine_id.py -v

# Run with coverage
python3 -m pytest tests/ --cov=. -v
```

---

## Error Handling

### Exit Codes

**Standard exit codes:**

- `0` - Success
- `1` - General error (file not found, invalid input, etc.)

```python
def main() -> None:
    try:
        process()
        sys.exit(0)
    except FileNotFoundError:
        uwu.error("File not found")
        sys.exit(1)
    except Exception as e:
        uwu.error(f"Unexpected error: {e}")
        sys.exit(1)
```

### Error Messages

**Use UWU for all error messages:**

```python
# ✅ CORRECT
uwu.error(f"Host directory '{host_dir}' not found")
uwu.error(f"Invalid hostname '{hostname}'. Use alphanumeric characters only.")

# ❌ WRONG
print(f"ERROR: {message}", file=sys.stderr)
raise ValueError("Invalid hostname")
```

### Validation Patterns

**Validate early, fail fast:**

```python
def main(hostname: str | None) -> None:
    # Check for required arguments first
    if hostname is None:
        click.echo(click.get_current_context().get_help())
        sys.exit(0)

    # Validate input
    if not validate_hostname(hostname):
        uwu.error(f"Invalid hostname '{hostname}'")
        uwu.info("Use only alphanumeric characters, hyphens, and underscores")
        sys.exit(1)
```

---

## Command-Line Interface Standards

### Argument Patterns

**Arguments vs Options:**

- Use **arguments** for primary input (e.g., hostname)
- Use **options** for modifiers (e.g., --verbose, --force)

```python
# ✅ CORRECT
@click.argument("hostname", required=False)
@click.option("-v", "--verbose", is_flag=True)
@click.option("-f", "--force", is_flag=True)

# ❌ WRONG
@click.option("hostname", required=True)  # Should be argument
@click.option("--verbose", required=True)  # Should be flag
```

### Required vs Optional

**Arguments can be optional if help should be shown:**

```python
def main(hostname: str | None) -> None:
    """Script does something with HOSTNAME.

    If HOSTNAME is not provided, shows help.
    """
    if hostname is None:
        click.echo(click.get_current_context().get_help())
        sys.exit(0)
```

### Short & Long Forms

**Every option must have both:**

```python
# ✅ CORRECT
@click.option("-v", "--verbose", ...)
@click.option("-f", "--force", ...)
@click.option("-q", "--quiet", ...)

# ❌ WRONG
@click.option("--verbose", ...)  # Missing short form
```

**CRITICAL STANDARDS:**
- Always use **hyphenated** format: `--no-confirm` not `--noconfirm`
- Common patterns:
  - `-f, --force` - Force operations
  - `-v, --verbose` - Verbose output
  - `-s, --silent` - Silent mode
  - `-n, --no-confirm` - Skip confirmations
  - `-h, --help` - Show help (auto-provided by Click)

### Conflicting Options

**Validate mutually exclusive options:**

```python
def main(verbose: bool, quiet: bool) -> None:
    if verbose and quiet:
        uwu.error("Cannot use both --verbose and --quiet")
        sys.exit(1)
```

### Auto-Discovery with Fallback Patterns

**When auto-discovering values, always provide sensible defaults:**

```python
# Example: Auto-discover SSH port with fallback
def discover_ssh_port(hostname: str) -> int:
    """Try to discover SSH port, fallback to default."""
    try:
        # Try to discover via config
        port = run_explore_config(hostname, "services.ssh.port")
        if port:
            return int(port)
    except Exception:
        pass

    # Fallback to default
    uwu.warn(f"Could not discover SSH port for {hostname}, using default 42042")
    return 42042
```

**Best practices:**
- Try to auto-discover first
- If discovery fails, warn the user and use default
- Don't fail - provide the fallback value
- Document what the default is and why

---

## Documentation Standards

### Docstrings: Google Style

**All functions MUST have docstrings:**

```python
def generate_id() -> str:
    """Generate a random machine ID.

    Returns:
        str: Machine ID as a 32-character hex string

    Raises:
        ValueError: If ID generation fails
    """
    return str(uuid4()).replace("-", "")

def save_file(path: Path, data: str) -> None:
    """Save data to a file.

    Args:
        path: Path where file should be saved
        data: Data to write to file

    Raises:
        OSError: If file cannot be written
    """
    path.write_text(data)
```

### Module Docstring

**Every script starts with a module docstring:**

```python
#!/usr/bin/env python3
"""Generate a random machine-id and save it to the specified host's directory.

This script generates a UUID and saves it to hosts/<hostname>/secrets/machine-id
for use in the MGK Fleet infrastructure management system.

Usage:
    gen-machine-id <hostname>
    gen-machine-id --force <hostname>
"""
```

### Help Text Standards

**Be generic, not specific to implementation details:**

```python
# ✅ GOOD - Generic
@click.command()
def main() -> None:
    """Deploy NixOS configurations to hosts.

    This command deploys configuration changes to specified hosts.
    """

# ❌ BAD - Too specific
@click.command()
def main() -> None:
    """Deploy NixOS configuration to bare metal host.

    This command deploys to bare metal infrastructure only.
    """
```

**Why this matters:**
- Keeps help text relevant even if implementation changes
- Don't hardcode specific deployment targets (bare metal, VM, etc.)
- Focus on what the command does, not how it does it
- Makes scripts more flexible and maintainable

---

## Interactive vs Non-Interactive Modes

### The --no-confirm Standard

**All destructive or important operations should support `--no-confirm` (or `-n`):**

```python
@click.option(
    "-n",
    "--no-confirm",
    is_flag=True,
    help="Skip all confirmation prompts (use with extreme caution!)"
)
def main(no_confirm: bool, ...) -> None:
    """Perform a destructive operation."""
    if not no_confirm:
        if not click.confirm("This will overwrite existing data. Continue?"):
            uwu.info("Aborted.")
            sys.exit(0)

    # Proceed with operation
```

**Key principles:**
- The flag name is always `--no-confirm` (hyphenated)
- Use `-n` as the short form (consistent across all scripts)
- Provide helpful warning in help text
- When used, skip ALL confirmation prompts (not just one)
- Default behavior should be to prompt for destructive operations

### Auto-Discovery + Confirmation Bypass

**When auto-discovering values, `--no-confirm` should bypass the prompt:**

```python
def main(from_host: str, to_host: str, no_confirm: bool) -> None:
    # Auto-discover SSH port
    from_port = discover_ssh_port(from_host)
    if from_port != 42042:  # If not default
        if no_confirm:
            uwu.info(f"Using auto-discovered port {from_port}")
        else:
            if not click.confirm(f"Use SSH port {from_port} for {from_host}?"):
                from_port = click.prompt("Enter SSH port", type=int, default=42042)

    # Rest of logic...
```

**Pattern:**
1. Try to auto-discover the value
2. If different from default, prompt user (unless `--no-confirm`)
3. With `--no-confirm`, use the discovered value without prompting
4. This makes automation easier while keeping safety for interactive use

### JSON Parsing from External Commands

**When parsing JSON from explore-config or other commands:**

```python
import json
import subprocess

def run_explore_config(hostname: str, option_path: str) -> str:
    """Run explore-config and return the option value."""
    script_dir = Path(__file__).parent
    repo_root = script_dir.parent
    script_path = repo_root / "bin" / "explore-config"

    result = subprocess.run(
        ["python", str(script_path), "--raw", option_path, hostname],
        cwd=repo_root,
        capture_output=True,
        text=True,
        timeout=10
    )

    if result.returncode != 0:
        raise RuntimeError(f"explore-config failed: {result.stderr}")

    try:
        data = json.loads(result.stdout)
        return data.get("value", "")
    except json.JSONDecodeError as e:
        raise RuntimeError(f"Invalid JSON from explore-config: {e}")
```

**Critical lessons:**
- Always set timeout on subprocess.run
- Check returncode before parsing JSON
- Wrap JSON parsing in try-except
- Provide meaningful error messages
- Pass cwd=repo_root to ensure commands run from correct location

---

## Common Patterns

### 1. Repository Root Detection

**Scripts locate the repository root:**

```python
# Get script directory and repository root
script_dir = Path(__file__).parent
repo_root = script_dir.parent

# Change to repository root
os.chdir(repo_root)
```

### 2. Path Construction

**Use pathlib for all path operations:**

```python
from pathlib import Path

# ✅ CORRECT
host_dir = Path(f"hosts/{hostname}")
config_file = host_dir / "config.nix"

# ❌ WRONG
host_dir = f"hosts/{hostname}"
config_file = f"{host_dir}/config.nix"
```

### 3. Confirmations

**Use Click's confirm for user prompts:**

```python
if output_file.exists():
    if not click.confirm(f"File '{output_file}' exists. Overwrite?"):
        uwu.info("Aborting.")
        sys.exit(0)
    uwu.info("Overwriting existing file...")
```

### 4. Exit Code Patterns

**Proper exit codes:**

```python
def main() -> None:
    if error_condition:
        uwu.error("Error occurred")
        sys.exit(1)  # Fail with error

    if user_cancels:
        uwu.info("Cancelled by user")
        sys.exit(0)  # Cancel is not an error

    # Success
    uwu.info("Completed successfully")
    sys.exit(0)  # Explicit success
```

---

## Examples

### Example 1: Complete Script

```python
#!/usr/bin/env python3
"""Generate a machine-id for a host."""

import sys
from pathlib import Path
from uuid import uuid4

import uwu
import click


def generate_machine_id() -> str:
    """Generate a random machine ID.

    Returns:
        str: Machine ID as a 32-character hex string
    """
    return str(uuid4()).replace("-", "")


def validate_hostname(hostname: str) -> bool:
    """Validate that a hostname is acceptable.

    Args:
        hostname: The hostname to validate

    Returns:
        bool: True if valid, False otherwise
    """
    if not hostname:
        return False
    return all(c.isalnum() or c in "-_" for c in hostname)


@click.command(context_settings=dict(help_option_names=["-h", "--help"]))
@click.argument("hostname", required=False)
@click.option(
    "-f",
    "--force",
    is_flag=True,
    help="Overwrite existing machine-id without confirmation"
)
@click.option(
    "-v",
    "--verbose",
    is_flag=True,
    help="Show detailed output"
)
def main(hostname: str | None, force: bool, verbose: bool) -> None:
    """Generate and save a machine-id for HOSTNAME.

    If HOSTNAME is not provided, this command will show help.

    Examples:
        gen-machine-id nixos-01
        gen-machine-id --force nixos-01
        gen-machine-id -v -f nixos-01
    """
    if hostname is None:
        click.echo(click.get_current_context().get_help())
        sys.exit(0)

    if not validate_hostname(hostname):
        uwu.error(f"Invalid hostname '{hostname}'")
        sys.exit(1)

    if verbose:
        uwu.set_verbose_level_3()

    script_dir = Path(__file__).parent
    repo_root = script_dir.parent
    os.chdir(repo_root)

    host_dir = Path(f"hosts/{hostname}")
    id_file = host_dir / "secrets" / "machine-id"

    if not host_dir.exists():
        uwu.error(f"Host directory '{host_dir}' not found")
        sys.exit(1)

    if id_file.exists() and not force:
        if not click.confirm(f"File '{id_file}' exists. Overwrite?"):
            uwu.info("Aborting")
            sys.exit(0)

    try:
        machine_id = generate_machine_id()
        id_file.write_text(machine_id + "\n")
        uwu.info(f"Successfully generated machine-id for {hostname}")
    except OSError as e:
        uwu.error(f"Failed to write file: {e}")
        sys.exit(1)


if __name__ == "__main__":
    main()
```

### Example 2: Complete Test

```python
"""Tests for gen-machine-id script."""

import subprocess
from pathlib import Path


def test_gen_machine_id_help():
    """Test that gen-machine-id --help works."""
    script_path = Path(__file__).parent.parent / "gen-machine-id"
    result = subprocess.run(
        ["python", str(script_path), "--help"],
        capture_output=True,
        text=True
    )
    assert result.returncode == 0
    assert "Usage:" in result.stdout
    assert "Generate and save a machine-id" in result.stdout


def test_gen_machine_id_force_option():
    """Test that gen-machine-id --force works."""
    hostname = "test-host-force"
    repo_root = Path(__file__).parent.parent.parent
    host_dir = repo_root / "hosts" / hostname
    host_dir.mkdir(parents=True, exist_ok=True)
    secrets_dir = host_dir / "secrets"
    secrets_dir.mkdir(parents=True, exist_ok=True)

    script_path = Path(__file__).parent.parent / "gen-machine-id"
    result = subprocess.run(
        ["python", str(script_path), "--force", hostname],
        cwd=repo_root,
        capture_output=True,
        text=True
    )

    assert result.returncode == 0
    assert "Successfully generated" in result.stdout

    id_file = secrets_dir / "machine-id"
    assert id_file.exists()
```

---

## Quick Reference

### Running Tests

```bash
# All tests (from bin/tests/)
python -m pytest -v

# Specific test file
python -m pytest test_gen_machine_id.py -v

# With coverage
python -m pytest --cov=../../ -v

# Run from project root
python -m pytest bin/tests/ -v
```

### Type Checking

```bash
# Single script
python -m mypy --strict bin/gen-machine-id

# Test files (all must pass)
python -m mypy --strict bin/tests/test_*.py

# All Python files
python -m mypy --strict bin/ lib/python/
```

### Common Commands

```bash
# Make executable
chmod +x bin/*

# Run script with help
./bin/gen-machine-id --help

# Test raw output
./bin/list-hosts -a --raw

# Run all tests
cd bin/tests && python -m pytest -v
```

---

## Summary for LLMs

When writing Python code for this project:

### MANDATORY Requirements

1. **Type EVERYTHING** - mypy --strict must pass with zero errors
   - All functions: `def func() -> None:`
   - All variables with type hints where helpful
   - Test functions: `def test_name() -> None:`

2. **Use Click** for CLI with proper patterns:
   - `context_settings=dict(help_option_names=["-h", "--help"])`
   - All options need BOTH short and long forms
   - Use hyphenated format: `--no-confirm` NOT `--noconfirm`

3. **Use UWU** for all user output (not print statements):
   - `uwu.error()` for errors (level 1, stderr)
   - `uwu.warn()` for warnings (level 0, stderr)
   - `uwu.info()` for info messages (level 2, stdout)
   - `uwu.debug()` for debug (level 3, only verbose)

4. **Test EVERYTHING** - comprehensive pytest tests:
   - Subprocess testing pattern
   - `timeout=5` on all subprocess.run calls
   - Path calculation: `Path(__file__).parent.parent.parent / "bin" / "script"`

5. **Validate early** - check inputs before processing

6. **Document clearly** - Google-style docstrings

7. **Auto-discovery with fallbacks** - try to discover, use sensible defaults

### CRITICAL Standards

- **Directory structure:** Scripts in `bin/`, UWU in `lib/python/uwu/uwu.py`
- **Help text:** Be generic ("to hosts" not "to bare metal")
- **--no-confirm:** Always hyphenated, short form `-n`, skip ALL prompts
- **Click behavior:** Shows help and exits 0 (not error) when missing args
- **Type annotations:** Even test functions need `-> None`
- **Path handling:** Use pathlib.Path, not strings
- **Exit codes:** 0 = success, 1 = error, user cancellation = 0

### Template for New Scripts

```python
#!/usr/bin/env python3
"""Brief description of what this does."""

import sys
from pathlib import Path

import uwu
import click


# Helper functions here
def helper_function() -> None:
    """Docstring required."""
    pass


@click.command(context_settings=dict(help_option_names=["-h", "--help"]))
@click.argument("required_arg", required=False)
@click.option("-v", "--verbose", is_flag=True, help="Verbose output")
@click.option("-n", "--no-confirm", is_flag=True, help="Skip confirmations")
def main(required_arg: str | None, verbose: bool, no_confirm: bool) -> None:
    """What this command does.

    Examples:
        command-name arg
        command-name --verbose arg
    """
    if required_arg is None:
        click.echo(click.get_current_context().get_help())
        sys.exit(0)

    if verbose:
        uwu.set_verbose_level_3()

    # Main logic here
    pass


if __name__ == "__main__":
    main()
```

### Anti-Patterns to AVOID

❌ `print()` for output (use uwu functions)
❌ Missing type annotations (mypy --strict will fail)
❌ `--noconfirm` without hyphen (must be `--no-confirm`)
❌ Only `--verbose` without `-v` short form
❌ Failing on auto-discovery (should warn and use fallback)
❌ Ignoring user cancellations (exit 0, not 1)
❌ Hardcoding "bare metal" in help text
❌ Tests without `-> None` annotation

**Remember: This project prioritizes type safety, user experience, comprehensive testing, and automation friendliness over speed of development.**
