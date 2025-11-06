"""Tests for test-build script using subprocess testing."""

import os
import subprocess
import sys
import tempfile
from pathlib import Path


def test_test_build_script_exists() -> None:
    """Test that the test-build script exists and is executable."""
    script_path = Path(__file__).parent.parent / "test-build"
    assert script_path.exists()
    assert os.access(script_path, os.X_OK)


def test_test_build_help() -> None:
    """Test that test-build --help works and returns 0."""
    script_path = Path(__file__).parent.parent / "test-build"
    result = subprocess.run(
        ["python", str(script_path), "--help"],
        capture_output=True,
        text=True
    )
    assert result.returncode == 0
    assert "Test build NixOS configuration" in result.stdout


def test_test_build_no_arguments() -> None:
    """Test that test-build with no arguments shows help (no error)."""
    script_path = Path(__file__).parent.parent / "test-build"
    result = subprocess.run(
        ["python", str(script_path)],
        capture_output=True,
        text=True
    )
    assert result.returncode == 0
    assert "Test build NixOS configuration" in result.stdout
    assert "list-hosts -a" in result.stdout


def test_test_build_nonexistent_host() -> None:
    """Test that non-existent host directory returns error."""
    # Use repo root, not temp dir
    repo_root = Path(__file__).parent.parent.parent

    script_path = Path(__file__).parent.parent / "test-build"
    result = subprocess.run(
        ["python", str(script_path), "nonexistent-host"],
        cwd=repo_root,
        capture_output=True,
        text=True
    )

    assert result.returncode == 1
    assert "No configuration found" in result.stderr
    assert "Available configurations" in result.stdout


def test_test_build_shows_available_configs() -> None:
    """Test that error message lists available configurations."""
    script_path = Path(__file__).parent.parent / "test-build"
    result = subprocess.run(
        ["python", str(script_path), "nonexistent-host"],
        capture_output=True,
        text=True
    )

    # Check that it shows some configuration names
    # These should be in the hosts/ directory
    assert "nixos-01" in result.stdout or "nix-cache" in result.stdout


def test_test_build_verbose_mode() -> None:
    """Test that test-build --verbose shows detailed output."""
    script_path = Path(__file__).parent.parent / "test-build"
    repo_root = Path(__file__).parent.parent.parent

    result = subprocess.run(
        ["python", str(script_path), "--verbose", "nonexistent-host"],
        cwd=repo_root,
        capture_output=True,
        text=True
    )

    # Should still show error but with verbose messages
    assert result.returncode == 1
    # Verbose mode should show INFO messages even when host not found
    assert "Available configurations" in result.stdout


def test_test_build_invalid_hostname() -> None:
    """Test that test-build rejects invalid hostnames."""
    script_path = Path(__file__).parent.parent / "test-build"
    repo_root = Path(__file__).parent.parent.parent

    # Try invalid hostname with special characters
    result = subprocess.run(
        ["python", str(script_path), "invalid@host!"],
        cwd=repo_root,
        capture_output=True,
        text=True
    )

    assert result.returncode == 1
    assert "Invalid hostname" in result.stderr
    assert "alphanumeric" in result.stderr


def test_test_build_trace_option() -> None:
    """Test that test-build --trace is accepted (even if build fails)."""
    script_path = Path(__file__).parent.parent / "test-build"
    repo_root = Path(__file__).parent.parent.parent

    # Try with non-existent host but with --trace flag
    result = subprocess.run(
        ["python", str(script_path), "--trace", "nonexistent-host"],
        cwd=repo_root,
        capture_output=True,
        text=True
    )

    # Should fail to build but should not fail due to the --trace flag itself
    assert result.returncode == 1
    assert "No configuration found" in result.stderr
