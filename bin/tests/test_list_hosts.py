"""Tests for list-hosts script using subprocess testing."""

import json
import os
import subprocess
import tempfile
from pathlib import Path


def test_list_hosts_script_exists() -> None:
    """Test that the list-hosts script exists and is executable."""
    script_path = Path(__file__).parent.parent / "list-hosts"
    assert script_path.exists()
    assert os.access(script_path, os.X_OK)


def test_list_hosts_help() -> None:
    """Test that list-hosts --help works and returns 0."""
    script_path = Path(__file__).parent.parent / "list-hosts"
    result = subprocess.run(
        ["python", str(script_path), "--help"],
        capture_output=True,
        text=True
    )
    assert result.returncode == 0
    assert "Usage:" in result.stdout
    assert "List available hosts" in result.stdout


def test_list_hosts_without_all_flag() -> None:
    """Test that list-hosts without --all flag shows help."""
    script_path = Path(__file__).parent.parent / "list-hosts"
    result = subprocess.run(
        ["python", str(script_path)],
        capture_output=True,
        text=True
    )
    assert result.returncode == 0
    assert "Usage:" in result.stdout
    assert "List available hosts" in result.stdout


def test_list_hosts_lists_hosts() -> None:
    """Test that list-hosts --all lists available hosts."""
    script_path = Path(__file__).parent.parent / "list-hosts"
    repo_root = Path(__file__).parent.parent.parent
    result = subprocess.run(
        ["python", str(script_path), "--all"],
        cwd=repo_root,
        capture_output=True,
        text=True
    )
    assert result.returncode == 0

    # Check that it found some hosts
    # These should be in the hosts/ directory
    assert "nixos-01" in result.stdout or "nix-cache" in result.stdout
    assert "nixos-01" in result.stdout or "test-host" in result.stdout


def test_list_hosts_quiet_mode() -> None:
    """Test that list-hosts --quiet outputs only host names."""
    script_path = Path(__file__).parent.parent / "list-hosts"
    repo_root = Path(__file__).parent.parent.parent
    result = subprocess.run(
        ["python", str(script_path), "--all", "--quiet"],
        cwd=repo_root,
        capture_output=True,
        text=True
    )
    assert result.returncode == 0

    # Should only contain host names, no bullets or formatting
    lines = result.stdout.strip().split("\n")
    assert len(lines) > 0
    for line in lines:
        # Each line should be just a hostname (letters, numbers, hyphens)
        assert not line.startswith("  •"), "Should not have bullet formatting in quiet mode"
        assert not line.startswith("["), "Should not have emoji in quiet mode"


def test_list_hosts_raw_json_mode() -> None:
    """Test that list-hosts --raw outputs JSON array."""
    script_path = Path(__file__).parent.parent / "list-hosts"
    repo_root = Path(__file__).parent.parent.parent
    result = subprocess.run(
        ["python", str(script_path), "--all", "--raw"],
        cwd=repo_root,
        capture_output=True,
        text=True
    )
    assert result.returncode == 0

    # Should be valid JSON
    hosts = json.loads(result.stdout)
    assert isinstance(hosts, list)
    assert len(hosts) > 0

    # Each host should be a string
    for host in hosts:
        assert isinstance(host, str)


def test_list_hosts_exclude_option() -> None:
    """Test that list-hosts --exclude filters out hosts."""
    script_path = Path(__file__).parent.parent / "list-hosts"
    repo_root = Path(__file__).parent.parent.parent
    result = subprocess.run(
        ["python", str(script_path), "--all", "--exclude", "test"],
        cwd=repo_root,
        capture_output=True,
        text=True
    )
    assert result.returncode == 0

    # Should not contain 'test-host' (filtered out)
    # But should contain other hosts
    assert "test-host" not in result.stdout
    assert "nixos-01" in result.stdout or "nix-cache" in result.stdout


def test_list_hosts_multiple_excludes() -> None:
    """Test that list-hosts can exclude multiple patterns."""
    script_path = Path(__file__).parent.parent / "list-hosts"
    repo_root = Path(__file__).parent.parent.parent
    result = subprocess.run(
        ["python", str(script_path), "--all", "--exclude", "test", "--exclude", "cache"],
        cwd=repo_root,
        capture_output=True,
        text=True
    )
    assert result.returncode == 0

    # Should not contain test or cache hosts
    assert "test-host" not in result.stdout
    assert "nix-cache" not in result.stdout


def test_list_hosts_verbose_mode() -> None:
    """Test that list-hosts --verbose provides debug output."""
    script_path = Path(__file__).parent.parent / "list-hosts"
    repo_root = Path(__file__).parent.parent.parent
    result = subprocess.run(
        ["python", str(script_path), "--all", "--verbose"],
        cwd=repo_root,
        capture_output=True,
        text=True
    )
    assert result.returncode == 0

    # Verbose mode should include debug messages
    assert "Found" in result.stdout


def test_list_hosts_exclude_multiple_patterns() -> None:
    """Test that list-hosts can exclude hosts with multiple patterns."""
    script_path = Path(__file__).parent.parent / "list-hosts"
    repo_root = Path(__file__).parent.parent.parent

    # Create test hosts with different patterns
    test_hosts = ["test-host-1", "cache-server", "test-db"]
    for host in test_hosts:
        host_dir = repo_root / "hosts" / host
        host_dir.mkdir(parents=True, exist_ok=True)

    try:
        result = subprocess.run(
            ["python", str(script_path), "--all", "--exclude", "test", "--exclude", "cache"],
            cwd=repo_root,
            capture_output=True,
            text=True
        )

        assert result.returncode == 0

        # Should not contain test or cache hosts
        assert "test-host-1" not in result.stdout
        assert "cache-server" not in result.stdout

        # But should contain other hosts
        assert "nixos-01" in result.stdout or "test-host" in result.stdout

    finally:
        # Clean up test hosts
        for host in test_hosts:
            host_dir = repo_root / "hosts" / host
            if host_dir.exists():
                import shutil
                shutil.rmtree(host_dir)


def test_list_hosts_raw_with_exclude() -> None:
    """Test that list-hosts --raw works with --exclude."""
    script_path = Path(__file__).parent.parent / "list-hosts"
    repo_root = Path(__file__).parent.parent.parent
    result = subprocess.run(
        ["python", str(script_path), "--all", "--raw", "--exclude", "test"],
        cwd=repo_root,
        capture_output=True,
        text=True
    )
    assert result.returncode == 0

    # Should be valid JSON
    hosts = json.loads(result.stdout)
    assert isinstance(hosts, list)

    # Should not contain 'test-host'
    assert "test-host" not in result.stdout
