"""Insurance tests for attic-config-server script.

These tests verify that attic-config-server script:
- Validates arguments correctly
- Shows correct help and messages
- Token creation happens BEFORE sanity checks (critical fix for boot-strapping issue)

Tests avoid actual Attic operations - they test argument validation and script structure.
"""

import os
import re
import subprocess
import sys
from pathlib import Path


def test_attic_config_server_script_exists() -> None:
    """Test that the attic-config-server script exists and is executable."""
    script_path = Path(__file__).parent.parent.parent / "lib" / "scripts" / "attic-config-server"
    assert script_path.exists()
    assert os.access(script_path, os.X_OK)


def test_attic_config_server_help() -> None:
    """Test that attic-config-server --help works and returns 0."""
    script_path = Path(__file__).parent.parent.parent / "lib" / "scripts" / "attic-config-server"
    result = subprocess.run(
        [str(script_path), "--help"],
        capture_output=True,
        text=True,
        timeout=5
    )
    assert result.returncode == 0
    assert "initial, idempotent setup" in result.stdout


def test_attic_config_server_help_short() -> None:
    """Test that attic-config-server -h works."""
    script_path = Path(__file__).parent.parent.parent / "lib" / "scripts" / "attic-config-server"
    result = subprocess.run(
        [str(script_path), "-h"],
        capture_output=True,
        text=True,
        timeout=5
    )
    assert result.returncode == 0
    assert "initial, idempotent setup" in result.stdout


def test_token_creation_order_critical_fix() -> None:
    """CRITICAL FIX TEST: Verify token creation happens BEFORE sanity checks.

    This test ensures the bug is fixed where sanity checks were called before
    token creation, causing attic-bootstrap.service to fail on initial boot.

    Bug: sanity_checks() called at line 277, token created at line 288
    Fix: token must be created (line 280) BEFORE sanity_checks (line 283)
    """
    script_path = Path(__file__).parent.parent.parent / "lib" / "scripts" / "attic-config-server"
    script_content = script_path.read_text()

    # Find the _main() function
    main_function_match = re.search(r'_main\(\)\s*{.*?(?=^# ---|\Z)', script_content, re.DOTALL | re.MULTILINE)
    assert main_function_match is not None, "Could not find _main() function"

    main_function_body = main_function_match.group(0)

    # Find positions of critical function calls
    set_vars_pos = main_function_body.find('_set_vars')
    create_token_pos = main_function_body.find('_create_token')
    sanity_checks_pos = main_function_body.find('_sanity_checks')
    restart_atticd_pos = main_function_body.find('_restart_atticd')

    # All functions should exist in the main body
    assert set_vars_pos != -1, "_set_vars not found in _main()"
    assert create_token_pos != -1, "_create_token not found in _main()"
    assert sanity_checks_pos != -1, "_sanity_checks not found in _main()"
    assert restart_atticd_pos != -1, "_restart_atticd not found in _main()"

    # CRITICAL FIX VERIFICATION:
    # 1. Token creation must happen BEFORE the first sanity check
    assert create_token_pos < sanity_checks_pos, (
        "CRITICAL BUG: _create_token must be called BEFORE _sanity_checks. "
        f"Token at {create_token_pos}, sanity_checks at {sanity_checks_pos}"
    )

    # 2. Variable setting must happen BEFORE token creation
    assert set_vars_pos < create_token_pos, (
        "_set_vars must be called before _create_token for proper initialization. "
        f"set_vars at {set_vars_pos}, create_token at {create_token_pos}"
    )

    # 3. First sanity check should come before restart
    assert sanity_checks_pos < restart_atticd_pos, (
        "_sanity_checks should be called before _restart_atticd. "
        f"sanity_checks at {sanity_checks_pos}, restart at {restart_atticd_pos}"
    )

    # Verify the fix comment exists
    assert "CRITICAL FIX" in main_function_body, (
        "Missing 'CRITICAL FIX' comment documenting the boot-strapping issue"
    )


def test_attic_config_server_no_arguments_shows_error() -> None:
    """Test that running attic-config-server with no arguments shows an error."""
    script_path = Path(__file__).parent.parent.parent / "lib" / "scripts" / "attic-config-server"
    result = subprocess.run(
        [str(script_path)],
        capture_output=True,
        text=True,
        timeout=5
    )
    # Should fail because sanity checks will fail without proper Attic setup
    assert result.returncode != 0
    # Should mention that it needs to be run on a configured Attic server
    assert "not active" in result.stderr or "not found" in result.stderr
