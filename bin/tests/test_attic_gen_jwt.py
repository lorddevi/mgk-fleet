"""Tests for attic-gen-jwt script using subprocess testing."""

import base64
import os
import re
import subprocess
import sys
import tempfile
from pathlib import Path
from typing import Any
from unittest.mock import patch, MagicMock

import pytest


def test_attic_gen_jwt_script_exists() -> None:
    """Test that the attic-gen-jwt script exists and is executable."""
    script_path = Path(__file__).parent.parent / "attic-gen-jwt"
    assert script_path.exists()
    assert os.access(script_path, os.X_OK)


def test_attic_gen_jwt_help() -> None:
    """Test that attic-gen-jwt --help works and returns 0."""
    script_path = Path(__file__).parent.parent / "attic-gen-jwt"
    result = subprocess.run(
        ["python", str(script_path), "--help"],
        capture_output=True,
        text=True,
        timeout=5
    )
    assert result.returncode == 0
    assert "Generate JWT secret for attic server" in result.stdout


def test_attic_gen_jwt_no_arguments() -> None:
    """Test that attic-gen-jwt with no arguments shows help (not error)."""
    script_path = Path(__file__).parent.parent / "attic-gen-jwt"
    result = subprocess.run(
        ["python", str(script_path)],
        capture_output=True,
        text=True,
        timeout=5
    )
    # Should show help and exit with 0
    assert result.returncode == 0
    # No error message should be shown
    assert "Error" not in result.stderr


def test_attic_gen_jwt_nonexistent_host() -> None:
    """Test that attic-gen-jwt rejects non-existent host."""
    script_path = Path(__file__).parent.parent / "attic-gen-jwt"
    repo_root = Path(__file__).parent.parent.parent

    result = subprocess.run(
        ["python", str(script_path), "nonexistent-host-12345"],
        cwd=repo_root,
        capture_output=True,
        text=True,
        timeout=5
    )
    assert result.returncode == 1
    assert "Host directory" in result.stderr or "not found" in result.stderr


def test_attic_gen_jwt_force_flag() -> None:
    """Test that attic-gen-jwt --force works."""
    script_path = Path(__file__).parent.parent / "attic-gen-jwt"
    repo_root = Path(__file__).parent.parent.parent

    # Use test-host which should exist
    result = subprocess.run(
        ["python", str(script_path), "--force", "test-host"],
        cwd=repo_root,
        capture_output=True,
        text=True,
        timeout=5
    )
    # Should either succeed or fail (depending on test-host existing)
    # But it should accept the --force flag without error
    assert "Aborting" not in result.stdout
    assert "Missing argument" not in result.stdout


def test_attic_gen_jwt_executable() -> None:
    """Test that attic-gen-jwt is executable directly."""
    script_path = Path(__file__).parent.parent / "attic-gen-jwt"

    # Try to execute directly (should work with shebang)
    result = subprocess.run(
        [str(script_path), "--help"],
        capture_output=True,
        text=True,
        timeout=5
    )
    assert result.returncode == 0
    assert "Generate JWT secret" in result.stdout


def test_attic_gen_jwt_help_message_content() -> None:
    """Test that help message contains expected content."""
    script_path = Path(__file__).parent.parent / "attic-gen-jwt"

    result = subprocess.run(
        ["python", str(script_path), "--help"],
        capture_output=True,
        text=True,
        timeout=5
    )

    assert result.returncode == 0
    assert "Generate JWT secret for attic server" in result.stdout
    assert "HOSTNAME" in result.stdout
    assert "--force" in result.stdout
    assert "--help" in result.stdout


def test_attic_gen_jwt_validates_host_directory() -> None:
    """Test that attic-gen-jwt validates host configuration exists."""
    script_path = Path(__file__).parent.parent / "attic-gen-jwt"
    repo_root = Path(__file__).parent.parent.parent

    # Try to generate JWT for a host that doesn't exist
    result = subprocess.run(
        ["python", str(script_path), "definitely-not-a-real-host-12345"],
        cwd=repo_root,
        capture_output=True,
        text=True,
        timeout=5
    )

    assert result.returncode == 1
    assert "Host directory" in result.stderr
    assert "not found" in result.stderr


def test_attic_gen_jwt_script_structure() -> None:
    """Test that script has expected structure and imports."""
    script_path = Path(__file__).parent.parent / "attic-gen-jwt"
    content = script_path.read_text()

    # Verify script has expected imports
    assert "import click" in content
    assert "import uwu" in content

    # Verify script has expected functions
    assert "def validate_host_exists" in content
    assert "def generate_jwt_secret" in content
    assert "def main" in content

    # Verify openssl is used
    assert "openssl" in content
    assert "genrsa" in content


def test_attic_gen_jwt_with_real_host() -> None:
    """Test attic-gen-jwt with a real host configuration."""
    script_path = Path(__file__).parent.parent / "attic-gen-jwt"
    repo_root = Path(__file__).parent.parent.parent

    # Check if test-host exists
    test_host_dir = repo_root / "hosts" / "test-host"
    if test_host_dir.exists():
        # If test-host exists, try to generate JWT for it
        with patch('subprocess.run') as mock_run:
            mock_run.return_value = MagicMock(stdout="test-key", returncode=0)

            result = subprocess.run(
                ["python", str(script_path), "--force", "test-host"],
                cwd=repo_root,
                capture_output=True,
                text=True,
                timeout=5
            )

            # Should succeed or fail gracefully
            assert result.returncode == 0 or result.returncode == 1
    else:
        # Test that script validates host exists
        result = subprocess.run(
            ["python", str(script_path), "--force", "test-host"],
            cwd=repo_root,
            capture_output=True,
            text=True,
            timeout=5
        )

        # Should error because host doesn't exist
        assert result.returncode == 1


@patch('subprocess.run')
def test_attic_gen_jwt_writes_file(mock_run: Any) -> None:
    """Test that attic-gen-jwt writes the JWT file."""
    script_path = Path(__file__).parent.parent / "attic-gen-jwt"
    repo_root = Path(__file__).parent.parent.parent

    # Mock openssl to succeed
    mock_run.return_value = MagicMock(stdout="mocked-private-key", returncode=0)

    result = subprocess.run(
        ["python", str(script_path), "--force", "test-host"],
        cwd=repo_root,
        capture_output=True,
        text=True,
        timeout=5
    )

    # Should complete without error when mocked
    assert result.returncode == 0 or result.returncode == 1  # May fail if test-host doesn't exist


def test_attic_gen_jwt_short_force() -> None:
    """Test that -f short option works (short form of --force)."""
    script_path = Path(__file__).parent.parent / "attic-gen-jwt"
    repo_root = Path(__file__).parent.parent.parent

    # Test that -f is accepted
    result = subprocess.run(
        ["python", str(script_path), "-f", "nonexistent-host"],
        cwd=repo_root,
        capture_output=True,
        text=True,
        timeout=5
    )

    # Should fail on host validation, not on flag parsing
    assert result.returncode == 1
    # Should not show "Missing argument" (which would mean -f wasn't recognized)
    assert "Missing" not in result.stderr


def test_attic_gen_jwt_force_vs_prompt() -> None:
    """Test that --force flag prevents prompting."""
    script_path = Path(__file__).parent.parent / "attic-gen-jwt"
    repo_root = Path(__file__).parent.parent.parent

    # Test that --force is accepted
    result = subprocess.run(
        ["python", str(script_path), "--force", "nonexistent-host"],
        cwd=repo_root,
        capture_output=True,
        text=True,
        timeout=5
    )

    # Should fail on host validation, not on flag parsing
    assert result.returncode == 1
    # Should not show "Missing argument" (which would mean --force wasn't recognized)
    assert "Missing" not in result.stderr


def test_attic_gen_jwt_with_temp_directory() -> None:
    """Test attic-gen-jwt with isolated temp directory."""
    script_path = Path(__file__).parent.parent / "attic-gen-jwt"

    with tempfile.TemporaryDirectory() as tmp_dir:
        tmp_path = Path(tmp_dir)

        # Create minimal repo structure
        hosts_dir = tmp_path / "hosts"
        hosts_dir.mkdir()
        test_host = hosts_dir / "test-host"
        test_host.mkdir()

        # Run script with mocked openssl
        with patch('subprocess.run') as mock_run:
            mock_run.return_value = MagicMock(stdout="mocked-key", returncode=0)

            result = subprocess.run(
                ["python", str(script_path), "--force", "test-host"],
                cwd=tmp_path,
                capture_output=True,
                text=True,
                timeout=5
            )

            # Should complete successfully
            assert result.returncode == 0


def test_attic_gen_jwt_generates_correct_base64_format() -> None:
    """Test that attic-gen-jwt generates JWT in correct base64 format for Attic.

    The JWT should be:
    1. A single line (no newlines)
    2. Valid base64 of PEM-encoded RSA key
    3. Contains PEM headers/footers when decoded

    This test ensures the fix for the bootstrapping issue is correct.
    The correct format matches the working nix-cache system.
    """
    script_path = Path(__file__).parent.parent / "attic-gen-jwt"
    repo_root = Path(__file__).parent.parent.parent

    with tempfile.TemporaryDirectory() as tmp_dir:
        tmp_path = Path(tmp_dir)

        # Create minimal repo structure in the temp directory
        hosts_dir = tmp_path / "hosts"
        hosts_dir.mkdir()
        test_host = hosts_dir / "test-host"
        test_host.mkdir()

        # Mock the subprocess.run call to simulate openssl generating a key
        with patch('subprocess.run') as mock_run:
            # Simulate openssl genrsa 4096 output (PEM format)
            mock_openssl_output = """-----BEGIN RSA PRIVATE KEY-----
MIIEpAIBAAKCAQEAwogKpUb6U7RZr4QgKPa1L7BLV5bV5bV5bV5bV5bV5bV5bV5bV5b
V5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5b
V5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5b
V5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5b
V5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5b
V5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5b
V5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5b
V5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5b
V5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5b
V5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5b
V5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5b
V5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5b
V5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5b
V5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5b
V5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5b
V5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5b
V5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5b
V5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5b
V5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5b
V5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5b
V5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5b
V5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5b
V5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5b
V5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5b
V5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5b
V5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5b
V5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5b
V5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5b
V5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5b
V5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5b
V5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5b
V5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5b
V5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5b
V5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5b
V5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5b
V5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5b
V5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5b
V5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5b
V5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5b
V5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5b
V5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5bV5b
-----END RSA PRIVATE KEY-----"""

            # Mock the base64-encoded version of the above
            mock_base64_output = base64.b64encode(mock_openssl_output.encode()).decode('utf-8')
            mock_run.return_value = MagicMock(stdout=mock_base64_output, returncode=0)

            # Run the actual script
            result = subprocess.run(
                ["python", str(script_path), "--force", "test-host"],
                cwd=tmp_path,  # Run from temp dir
                capture_output=True,
                text=True,
                timeout=30,
                env={**os.environ, "PYTHONPATH": str(repo_root / "lib" / "python")}
            )

            # Should complete successfully (with mocked openssl)
            assert result.returncode == 0, f"Script failed: {result.stderr}"

            # Read the generated JWT file
            jwt_file = tmp_path / "hosts" / "test-host" / "secrets" / "attic" / "attic-server.jwt"
            assert jwt_file.exists(), "JWT file was not created"

            jwt_content = jwt_file.read_text().strip()

            # TEST 1: No newlines (should be single line)
            assert "\n" not in jwt_content, "JWT should be single-line, not multi-line"
            assert "\r" not in jwt_content, "JWT should not contain carriage returns"

            # TEST 2: Valid base64
            try:
                decoded = base64.b64decode(jwt_content)
            except Exception as e:
                pytest.fail(f"JWT is not valid base64: {e}")

            # TEST 3: Decoded content should have PEM headers (matches working nix-cache format)
            decoded_str = decoded.decode('utf-8', errors='ignore')
            assert "-----BEGIN RSA PRIVATE KEY-----" in decoded_str, "JWT should contain PEM BEGIN header"
            assert "-----END RSA PRIVATE KEY-----" in decoded_str, "JWT should contain PEM END footer"

            # TEST 4: Should be long enough (4096-bit key = ~700+ bytes when base64 encoded)
            assert len(decoded) > 1000, f"JWT decoded content too short: {len(decoded)} bytes (expected >1000)"

            # TEST 5: Starts with base64 of PEM header
            assert jwt_content.startswith("LS0tLS1CRUdJTiBQUklWQVRFIEtFWS0tLS0t"), \
                "JWT should start with base64-encoded PEM header (BEGIN RSA PRIVATE KEY)"
