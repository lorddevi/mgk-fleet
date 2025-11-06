"""Insurance tests for day0-deploy script - validates logic without actual deployment.

These tests verify that day0-deploy script:
- Validates arguments correctly
- Shows correct help and messages
- Handles errors appropriately

Tests avoid actual deployment - they test argument validation and script structure.
"""

import os
import subprocess
import sys
from pathlib import Path
from unittest.mock import patch


def test_day0_deploy_script_exists() -> None:
    """Test that the day0-deploy script exists and is executable."""
    script_path = Path(__file__).parent.parent.parent / "bin" / "day0-deploy"
    assert script_path.exists()
    assert os.access(script_path, os.X_OK)


def test_day0_deploy_help() -> None:
    """Test that day0-deploy --help works and returns 0."""
    script_path = Path(__file__).parent.parent.parent / "bin" / "day0-deploy"
    result = subprocess.run(
        ["python", str(script_path), "--help"],
        capture_output=True,
        text=True,
        timeout=5
    )
    assert result.returncode == 0
    assert "Deploy NixOS configurations" in result.stdout
    assert "WARNING:" in result.stdout or "DESTRUCTIVE" in result.stdout


def test_day0_deploy_help_short() -> None:
    """Test that day0-deploy -h works."""
    script_path = Path(__file__).parent.parent.parent / "bin" / "day0-deploy"
    result = subprocess.run(
        ["python", str(script_path), "-h"],
        capture_output=True,
        text=True,
        timeout=5
    )
    assert result.returncode == 0
    assert "Deploy NixOS configuration" in result.stdout


def test_day0_deploy_noconfirm_short() -> None:
    """Test that day0-deploy -n works (short form of --no-confirm)."""
    script_path = Path(__file__).parent.parent.parent / "bin" / "day0-deploy"
    result = subprocess.run(
        ["python", str(script_path), "-n"],
        capture_output=True,
        text=True,
        timeout=5
    )
    # Should show help (missing arguments)
    assert result.returncode == 0
    assert "Deploy NixOS configuration" in result.stdout


def test_day0_deploy_no_arguments() -> None:
    """Test that day0-deploy with no arguments shows help (not error)."""
    script_path = Path(__file__).parent.parent.parent / "bin" / "day0-deploy"
    result = subprocess.run(
        ["python", str(script_path)],
        capture_output=True,
        text=True,
        timeout=5
    )
    # Should show help, not error
    assert result.returncode == 0
    assert "Deploy NixOS configuration" in result.stdout


def test_day0_deploy_missing_ip() -> None:
    """Test that day0-deploy with only hostname shows help (not error)."""
    script_path = Path(__file__).parent.parent.parent / "bin" / "day0-deploy"
    result = subprocess.run(
        ["python", str(script_path), "nixos-01"],
        capture_output=True,
        text=True,
        timeout=5
    )
    # Should show help, not error
    assert result.returncode == 0
    assert "Deploy NixOS configuration" in result.stdout


def test_day0_deploy_nonexistent_host() -> None:
    """Test that day0-deploy rejects non-existent host configuration."""
    script_path = Path(__file__).parent.parent.parent / "bin" / "day0-deploy"
    repo_root = Path(__file__).parent.parent.parent

    result = subprocess.run(
        ["python", str(script_path), "--no-confirm", "nonexistent-host-12345", "10.1.0.30"],
        cwd=repo_root,
        capture_output=True,
        text=True,
        timeout=5
    )
    assert result.returncode == 1
    assert "No configuration found for host" in result.stderr or "nonexistent-host" in result.stderr


def test_day0_deploy_executable() -> None:
    """Test that day0-deploy is executable directly."""
    script_path = Path(__file__).parent.parent.parent / "bin" / "day0-deploy"

    # Try to execute directly (should work with shebang)
    result = subprocess.run(
        [str(script_path), "--help"],
        capture_output=True,
        text=True,
        timeout=5
    )
    assert result.returncode == 0
    assert "Deploy NixOS configuration" in result.stdout


def test_day0_deploy_help_message_content() -> None:
    """Test that help message contains expected content."""
    script_path = Path(__file__).parent.parent.parent / "bin" / "day0-deploy"

    result = subprocess.run(
        ["python", str(script_path), "--help"],
        capture_output=True,
        text=True,
        timeout=5
    )

    assert result.returncode == 0
    assert "Deploy NixOS configurations to hosts" in result.stdout
    assert "WARNING" in result.stdout or "DESTRUCTIVE" in result.stdout
    assert "-n, --no-confirm" in result.stdout or ("-n" in result.stdout and "--no-confirm" in result.stdout)
    assert "-h, --help" in result.stdout or ("-h" in result.stdout and "--help" in result.stdout)
    assert "list-hosts" in result.stdout


def test_day0_deploy_validates_host_directory() -> None:
    """Test that day0-deploy validates host configuration exists."""
    script_path = Path(__file__).parent.parent.parent / "bin" / "day0-deploy"
    repo_root = Path(__file__).parent.parent.parent

    # Try to deploy to a host that doesn't exist
    result = subprocess.run(
        ["python", str(script_path), "--no-confirm", "definitely-not-a-real-host-12345", "10.1.0.30"],
        cwd=repo_root,
        capture_output=True,
        text=True,
        timeout=5
    )

    assert result.returncode == 1
    assert "No configuration found for host" in result.stderr


def test_day0_deploy_lists_available_configs() -> None:
    """Test that help shows reference to list-hosts script."""
    script_path = Path(__file__).parent.parent.parent / "bin" / "day0-deploy"

    result = subprocess.run(
        ["python", str(script_path), "--help"],
        capture_output=True,
        text=True,
        timeout=5
    )

    assert result.returncode == 0
    # Should reference list-hosts script for configurations
    assert "To see available host configurations" in result.stdout
    assert "list-hosts" in result.stdout
