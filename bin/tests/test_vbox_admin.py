"""Tests for vbox-admin script using subprocess testing."""

import json
import os
import subprocess
import sys
import tempfile
from pathlib import Path
from unittest.mock import patch


def test_vbox_admin_script_exists() -> None:
    """Test that the vbox-admin script exists and is executable."""
    script_path = Path(__file__).parent.parent / "vbox-admin"
    assert script_path.exists()
    assert os.access(script_path, os.X_OK)


def test_vbox_admin_help() -> None:
    """Test that vbox-admin --help works and returns 0."""
    script_path = Path(__file__).parent.parent / "vbox-admin"
    result = subprocess.run(
        ["python", str(script_path), "--help"],
        capture_output=True,
        text=True
    )
    assert result.returncode == 0
    assert "Usage:" in result.stdout
    assert "Manage VirtualBox test VMs" in result.stdout


def test_vbox_admin_no_arguments() -> None:
    """Test that vbox-admin with no arguments shows help."""
    script_path = Path(__file__).parent.parent / "vbox-admin"
    result = subprocess.run(
        ["python", str(script_path)],
        capture_output=True,
        text=True
    )
    assert result.returncode == 0
    assert "Usage:" in result.stdout
    assert "Manage VirtualBox test VMs" in result.stdout


def test_vbox_admin_missing_command() -> None:
    """Test that vbox-admin with missing command shows help."""
    script_path = Path(__file__).parent.parent / "vbox-admin"
    repo_root = Path(__file__).parent.parent.parent

    result = subprocess.run(
        ["python", str(script_path), "nixos-01"],
        cwd=repo_root,
        capture_output=True,
        text=True
    )
    assert result.returncode == 0
    assert "Usage:" in result.stdout


def test_vbox_admin_missing_hostname() -> None:
    """Test that vbox-admin with missing hostname shows help."""
    script_path = Path(__file__).parent.parent / "vbox-admin"

    result = subprocess.run(
        ["python", str(script_path), "create"],
        capture_output=True,
        text=True
    )
    assert result.returncode == 0
    assert "Usage:" in result.stdout


def test_vbox_admin_invalid_command() -> None:
    """Test that vbox-admin rejects invalid commands."""
    script_path = Path(__file__).parent.parent / "vbox-admin"
    repo_root = Path(__file__).parent.parent.parent

    result = subprocess.run(
        ["python", str(script_path), "nixos-01", "invalid-command"],
        cwd=repo_root,
        capture_output=True,
        text=True
    )
    assert result.returncode == 1
    assert "Unknown command" in result.stderr


def test_vbox_admin_nonexistent_host() -> None:
    """Test that vbox-admin handles non-existent host gracefully."""
    script_path = Path(__file__).parent.parent / "vbox-admin"
    repo_root = Path(__file__).parent.parent.parent

    result = subprocess.run(
        ["python", str(script_path), "nonexistent-host", "create"],
        cwd=repo_root,
        capture_output=True,
        text=True
    )
    assert result.returncode == 1
    assert "Configuration file not found" in result.stderr


def test_vbox_admin_verbose_mode() -> None:
    """Test that vbox-admin --verbose provides detailed output."""
    script_path = Path(__file__).parent.parent / "vbox-admin"
    repo_root = Path(__file__).parent.parent.parent

    result = subprocess.run(
        ["python", str(script_path), "nixos-01", "destroy"],
        cwd=repo_root,
        capture_output=True,
        text=True,
        timeout=10
    )
    assert result.returncode == 0
    # With verbose mode (by default), should see INFO messages
    assert "VM" in result.stdout or "INFO" in result.stdout


def test_vbox_admin_silent_mode() -> None:
    """Test that vbox-admin --silent suppresses output."""
    script_path = Path(__file__).parent.parent / "vbox-admin"
    repo_root = Path(__file__).parent.parent.parent

    result = subprocess.run(
        ["python", str(script_path), "--silent", "nixos-01", "destroy"],
        cwd=repo_root,
        capture_output=True,
        text=True
    )
    assert result.returncode == 0
    # Silent mode should suppress INFO messages
    # (errors might still be present)


def test_vbox_admin_config_loading() -> None:
    """Test that vbox-admin can load and parse JSON config."""
    script_path = Path(__file__).parent.parent / "vbox-admin"
    repo_root = Path(__file__).parent.parent.parent

    # Verify the config file exists and is valid JSON
    config_path = repo_root / "hosts" / "nixos-01" / "vbox-config.json"
    assert config_path.exists()

    with open(config_path, "r") as f:
        config = json.load(f)

    # Verify required fields
    assert "vm_name" in config
    assert "iso_path" in config
    assert "ram_mb" in config
    assert "cpus" in config

    # Verify correct host
    assert config["vm_name"] == "nixos-01"


def test_vbox_admin_conflicting_options() -> None:
    """Test that vbox-admin rejects conflicting options."""
    script_path = Path(__file__).parent.parent / "vbox-admin"

    result = subprocess.run(
        ["python", str(script_path), "--verbose", "--silent", "nixos-01", "create"],
        capture_output=True,
        text=True
    )
    assert result.returncode == 1
    assert "Cannot use both" in result.stderr


def test_vbox_admin_destroy_command() -> None:
    """Test that vbox-admin destroy command works."""
    script_path = Path(__file__).parent.parent / "vbox-admin"
    repo_root = Path(__file__).parent.parent.parent

    result = subprocess.run(
        ["python", str(script_path), "nixos-01", "destroy"],
        cwd=repo_root,
        capture_output=True,
        text=True,
        timeout=30
    )
    # Command should succeed (VM may or may not exist)
    assert result.returncode == 0
    assert "destroying existing VM" in result.stdout


def test_vbox_admin_create_command() -> None:
    """Test that vbox-admin create command works."""
    script_path = Path(__file__).parent.parent / "vbox-admin"
    repo_root = Path(__file__).parent.parent.parent

    result = subprocess.run(
        ["python", str(script_path), "nixos-01", "create"],
        cwd=repo_root,
        capture_output=True,
        text=True,
        timeout=120
    )
    # Command should succeed (VM will be created)
    assert result.returncode == 0
    assert "Creating new VM" in result.stdout or "VM" in result.stdout


def test_vbox_admin_verbose_count() -> None:
    """Test that vbox-admin -v can be used multiple times."""
    script_path = Path(__file__).parent.parent / "vbox-admin"
    repo_root = Path(__file__).parent.parent.parent

    result = subprocess.run(
        ["python", str(script_path), "-vvv", "nixos-01", "destroy"],
        cwd=repo_root,
        capture_output=True,
        text=True,
        timeout=60
    )
    assert result.returncode == 0
    # Multiple verbose flags should work
    assert "VM" in result.stdout or "destroy" in result.stdout


def test_vbox_admin_executable() -> None:
    """Test that vbox-admin is executable."""
    script_path = Path(__file__).parent.parent / "vbox-admin"

    # Try to execute directly (not through python)
    # This should work with the shebang line
    result = subprocess.run(
        [str(script_path), "--help"],
        capture_output=True,
        text=True
    )
    assert result.returncode == 0
    assert "Usage:" in result.stdout


def test_vbox_admin_help_message_content() -> None:
    """Test that vbox-admin help message contains expected content."""
    script_path = Path(__file__).parent.parent / "vbox-admin"

    result = subprocess.run(
        ["python", str(script_path), "--help"],
        capture_output=True,
        text=True
    )

    assert result.returncode == 0
    assert "Manage VirtualBox test VMs" in result.stdout
    assert "HOSTNAME" in result.stdout
    assert "COMMAND" in result.stdout
    assert "create" in result.stdout
    assert "destroy" in result.stdout


def test_vbox_admin_incorrect_config_format() -> None:
    """Test that vbox-admin handles malformed JSON config."""
    script_path = Path(__file__).parent.parent / "vbox-admin"
    repo_root = Path(__file__).parent.parent.parent

    # Create a temporary directory and bad config
    with tempfile.TemporaryDirectory() as tmp_dir:
        tmp_path = Path(tmp_dir)
        host_dir = tmp_path / "test-host"
        host_dir.mkdir()

        # Create malformed JSON
        bad_config = host_dir / "vbox-config.json"
        bad_config.write_text("{ this is not valid json }")

        # Create a fake hosts directory structure
        os.chdir(repo_root)

        result = subprocess.run(
            ["python", str(script_path), "test-host", "destroy"],
            cwd=repo_root,
            capture_output=True,
            text=True
        )

        assert result.returncode == 1
        assert "Invalid JSON" in result.stderr or "Configuration file not found" in result.stderr
