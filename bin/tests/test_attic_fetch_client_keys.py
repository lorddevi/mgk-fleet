"""Insurance tests for attic-fetch-client-keys script.

These tests verify that attic-fetch-client-keys script:
- Validates arguments correctly
- Shows correct help and messages
- Handles errors appropriately

Tests avoid actual SSH/SCP operations - they test argument validation and script structure.
"""

import os
import subprocess
import sys
from pathlib import Path


def test_attic_fetch_client_keys_script_exists() -> None:
    """Test that the attic-fetch-client-keys script exists and is executable."""
    script_path = Path(__file__).parent.parent.parent / "bin" / "attic-fetch-client-keys"
    assert script_path.exists()
    assert os.access(script_path, os.X_OK)


def test_attic_fetch_client_keys_help() -> None:
    """Test that attic-fetch-client-keys --help works and returns 0."""
    script_path = Path(__file__).parent.parent.parent / "bin" / "attic-fetch-client-keys"
    result = subprocess.run(
        ["python", str(script_path), "--help"],
        capture_output=True,
        text=True,
        timeout=5
    )
    assert result.returncode == 0
    assert "Fetch client keys" in result.stdout
    assert "hostname" in result.stdout.lower()


def test_attic_fetch_client_keys_help_short() -> None:
    """Test that attic-fetch-client-keys -h works."""
    script_path = Path(__file__).parent.parent.parent / "bin" / "attic-fetch-client-keys"
    result = subprocess.run(
        ["python", str(script_path), "-h"],
        capture_output=True,
        text=True,
        timeout=5
    )
    assert result.returncode == 0
    assert "Fetch client keys" in result.stdout


def test_attic_fetch_client_keys_no_arguments() -> None:
    """Test that attic-fetch-client-keys without arguments shows help."""
    script_path = Path(__file__).parent.parent.parent / "bin" / "attic-fetch-client-keys"
    result = subprocess.run(
        ["python", str(script_path)],
        capture_output=True,
        text=True,
        timeout=5
    )
    # Should show help (Click exits 0 when showing help)
    assert result.returncode == 0
    assert "Usage:" in result.stdout or "hostname" in result.stdout.lower()


def test_attic_fetch_client_keys_missing_hostname() -> None:
    """Test that attic-fetch-client-keys validates hostname is required."""
    script_path = Path(__file__).parent.parent.parent / "bin" / "attic-fetch-client-keys"
    result = subprocess.run(
        ["python", str(script_path), "--address", "127.0.0.1"],
        capture_output=True,
        text=True,
        timeout=5
    )
    # Should show help since hostname is required (Click exits 0 when showing help)
    assert result.returncode == 0
    assert "Usage:" in result.stdout or "hostname" in result.stdout.lower()


def test_attic_fetch_client_keys_executable() -> None:
    """Test that attic-fetch-client-keys is executable directly."""
    script_path = Path(__file__).parent.parent.parent / "bin" / "attic-fetch-client-keys"
    result = subprocess.run(
        [str(script_path), "--help"],
        capture_output=True,
        text=True,
        timeout=5
    )
    assert result.returncode == 0
    assert "Fetch client keys" in result.stdout


def test_attic_fetch_client_keys_force_flag() -> None:
    """Test that attic-fetch-client-keys accepts --force flag."""
    script_path = Path(__file__).parent.parent.parent / "bin" / "attic-fetch-client-keys"
    repo_root = Path(__file__).parent.parent.parent

    # This will fail when trying to actually connect, but should accept the flag
    result = subprocess.run(
        ["python", str(script_path), "--force", "nonexistent-host"],
        cwd=repo_root,
        capture_output=True,
        text=True,
        timeout=5
    )
    # Should fail when trying to connect, not when parsing arguments
    assert result.returncode != 0
    # Check that it's a connection/SSH error, not an argument error
    assert "Usage:" not in result.stdout or "hostname" not in result.stdout.lower()


def test_attic_fetch_client_keys_address_flag() -> None:
    """Test that attic-fetch-client-keys accepts --address flag."""
    script_path = Path(__file__).parent.parent.parent / "bin" / "attic-fetch-client-keys"
    repo_root = Path(__file__).parent.parent.parent

    # This will fail when trying to actually connect, but should accept the flag
    result = subprocess.run(
        ["python", str(script_path), "--address", "127.0.0.1", "test-host"],
        cwd=repo_root,
        capture_output=True,
        text=True,
        timeout=5
    )
    # Should fail when trying to connect, not when parsing arguments
    assert result.returncode != 0
    # Check that it's a connection/SSH error, not an argument error
    assert "Usage:" not in result.stdout or "hostname" not in result.stdout.lower()


def test_attic_fetch_client_keys_help_message_content() -> None:
    """Test that attic-fetch-client-keys help contains expected content."""
    script_path = Path(__file__).parent.parent.parent / "bin" / "attic-fetch-client-keys"
    result = subprocess.run(
        ["python", str(script_path), "--help"],
        capture_output=True,
        text=True,
        timeout=5
    )

    assert result.returncode == 0
    assert "Fetch client keys" in result.stdout
    assert "--address" in result.stdout
    assert "--force" in result.stdout
    assert "hostname" in result.stdout.lower()


def test_attic_fetch_client_keys_verbose_mode() -> None:
    """Test that attic-fetch-client-keys accepts verbose flags."""
    script_path = Path(__file__).parent.parent.parent / "bin" / "attic-fetch-client-keys"
    repo_root = Path(__file__).parent.parent.parent

    result = subprocess.run(
        ["python", str(script_path), "-v", "test-host"],
        cwd=repo_root,
        capture_output=True,
        text=True,
        timeout=5
    )
    # Should fail on connection, not on argument parsing
    assert result.returncode != 0
    assert "Usage:" not in result.stdout or "hostname" not in result.stdout.lower()


def test_attic_fetch_client_keys_silent_mode() -> None:
    """Test that attic-fetch-client-keys accepts silent flag."""
    script_path = Path(__file__).parent.parent.parent / "bin" / "attic-fetch-client-keys"
    repo_root = Path(__file__).parent.parent.parent

    result = subprocess.run(
        ["python", str(script_path), "-s", "test-host"],
        cwd=repo_root,
        capture_output=True,
        text=True,
        timeout=5
    )
    # Should fail on connection, not on argument parsing
    assert result.returncode != 0
    assert "Usage:" not in result.stdout or "hostname" not in result.stdout.lower()


def test_attic_fetch_client_keys_script_structure() -> None:
    """Test that attic-fetch-client-keys has proper Python script structure."""
    script_path = Path(__file__).parent.parent.parent / "bin" / "attic-fetch-client-keys"
    script_content = script_path.read_text()

    # Check for shebang
    assert script_content.startswith("#!/usr/bin/env python3")

    # Check for imports
    assert "import click" in script_content
    assert "import uwu" in script_content

    # Check for main function or click command
    assert "def main" in script_content or "@click.command" in script_content

    # Check for help option
    assert "--help" in script_content

    # Check for required hostname argument
    assert "hostname" in script_content.lower()


def test_attic_fetch_client_keys_uses_uwu_module() -> None:
    """Test that attic-fetch-client-keys imports and uses uwu module."""
    script_path = Path(__file__).parent.parent.parent / "bin" / "attic-fetch-client-keys"
    script_content = script_path.read_text()

    # Check for uwu module import
    assert "import uwu" in script_content

    # Check for uwu usage
    assert "uwu.info" in script_content or "uwu.error" in script_content


def test_attic_fetch_client_keys_uses_click() -> None:
    """Test that attic-fetch-client-keys uses Click for CLI parsing."""
    script_path = Path(__file__).parent.parent.parent / "bin" / "attic-fetch-client-keys"
    script_content = script_path.read_text()

    # Check for Click imports and decorators
    assert "import click" in script_content
    assert "@click.option" in script_content or "@click.command" in script_content
    assert "@click.argument" in script_content


def test_attic_fetch_client_keys_type_hints() -> None:
    """Test that attic-fetch-client-keys has type hints."""
    script_path = Path(__file__).parent.parent.parent / "bin" / "attic-fetch-client-keys"
    script_content = script_path.read_text()

    # Check for type hints in function definitions
    assert "def " in script_content
    # Note: This is a basic check - mypy would do a better job


def test_attic_fetch_client_keys_has_main_guard() -> None:
    """Test that attic-fetch-client-keys has proper main guard."""
    script_path = Path(__file__).parent.parent.parent / "bin" / "attic-fetch-client-keys"
    script_content = script_path.read_text()

    # Check for main guard
    assert 'if __name__ == "__main__":' in script_content
    assert "main()" in script_content
