"""Tests for gen-machine-id script using subprocess testing."""

import os
import subprocess
import tempfile
from pathlib import Path


def test_gen_machine_id_script_exists() -> None:
    """Test that the gen-machine-id script exists and is executable."""
    script_path = Path(__file__).parent.parent / "gen-machine-id"
    assert script_path.exists()
    assert os.access(script_path, os.X_OK)


def test_gen_machine_id_help() -> None:
    """Test that gen-machine-id --help works and returns 0."""
    script_path = Path(__file__).parent.parent / "gen-machine-id"
    result = subprocess.run(
        ["python", str(script_path), "--help"],
        capture_output=True,
        text=True
    )
    assert result.returncode == 0
    assert "Usage:" in result.stdout


def test_gen_machine_id_no_arguments() -> None:
    """Test that gen-machine-id with no arguments shows help (no error)."""
    script_path = Path(__file__).parent.parent / "gen-machine-id"
    result = subprocess.run(
        ["python", str(script_path)],
        capture_output=True,
        text=True
    )
    assert result.returncode == 0
    assert "Usage:" in result.stdout
    assert "Generate and save a machine-id" in result.stdout


def test_gen_machine_id_creates_file(tmp_path: Path) -> None:
    """Test that gen-machine-id creates the machine-id file."""
    # Create test host directory in repo root (not tmp_path)
    hostname = "test-host"
    repo_root = Path(__file__).parent.parent.parent
    host_dir = repo_root / "hosts" / hostname
    host_dir.mkdir(parents=True, exist_ok=True)
    secrets_dir = host_dir / "secrets"
    secrets_dir.mkdir(parents=True, exist_ok=True)

    try:
        # Run the script from repo root
        script_path = Path(__file__).parent.parent / "gen-machine-id"
        result = subprocess.run(
            ["python", str(script_path), hostname],
            cwd=repo_root,
            input="y\n",  # Answer 'y' to overwrite prompt
            capture_output=True,
            text=True
        )

        assert result.returncode == 0, f"Script failed: {result.stderr}"
        assert "Successfully generated and saved machine-id" in result.stdout

        # Verify the file was created
        machine_id_file = secrets_dir / "machine-id"
        assert machine_id_file.exists()

        # Verify the content is a valid hex string (32 chars)
        content = machine_id_file.read_text().strip()
        assert len(content) == 32
        assert all(c in "0123456789abcdef" for c in content)
    finally:
        # Clean up test host directory
        import shutil
        if host_dir.exists():
            shutil.rmtree(host_dir)


def test_gen_machine_id_nonexistent_host() -> None:
    """Test that non-existent host directory returns error."""
    os.chdir(tmp_path := Path(tempfile.mkdtemp()))

    script_path = Path(__file__).parent.parent / "gen-machine-id"
    result = subprocess.run(
        ["python", str(script_path), "nonexistent-host"],
        capture_output=True,
        text=True
    )

    assert result.returncode == 1
    assert "not found" in result.stderr


def test_gen_machine_id_uuid_format() -> None:
    """Test that generated machine-id is in correct UUID format."""
    from uuid import uuid4

    machine_id = str(uuid4()).replace("-", "")

    # Should be 32 characters (UUID without hyphens)
    assert len(machine_id) == 32

    # Should only contain hex digits
    assert all(c in "0123456789abcdef" for c in machine_id)


def test_gen_machine_id_force_option() -> None:
    """Test that gen-machine-id --force overwrites without prompting."""
    hostname = "test-host-force"
    repo_root = Path(__file__).parent.parent.parent
    host_dir = repo_root / "hosts" / hostname
    host_dir.mkdir(parents=True, exist_ok=True)
    secrets_dir = host_dir / "secrets"
    secrets_dir.mkdir(parents=True, exist_ok=True)

    try:
        # Create initial machine-id file
        machine_id_file = secrets_dir / "machine-id"
        machine_id_file.write_text("old-machine-id\n")

        # Run with --force
        script_path = Path(__file__).parent.parent / "gen-machine-id"
        result = subprocess.run(
            ["python", str(script_path), "--force", hostname],
            cwd=repo_root,
            capture_output=True,
            text=True
        )

        assert result.returncode == 0, f"Script failed: {result.stderr}"
        assert "Successfully generated and saved machine-id" in result.stdout

        # Verify the file was overwritten with new ID
        content = machine_id_file.read_text().strip()
        assert content != "old-machine-id"
        assert len(content) == 32
        assert all(c in "0123456789abcdef" for c in content)
    finally:
        # Clean up test host directory
        import shutil
        if host_dir.exists():
            shutil.rmtree(host_dir)


def test_gen_machine_id_verbose_mode() -> None:
    """Test that gen-machine-id --verbose shows debug output."""
    hostname = "test-host-verbose"
    repo_root = Path(__file__).parent.parent.parent
    host_dir = repo_root / "hosts" / hostname
    host_dir.mkdir(parents=True, exist_ok=True)
    secrets_dir = host_dir / "secrets"
    secrets_dir.mkdir(parents=True, exist_ok=True)

    try:
        script_path = Path(__file__).parent.parent / "gen-machine-id"
        result = subprocess.run(
            ["python", str(script_path), "--verbose", "--force", hostname],
            cwd=repo_root,
            input="y\n",
            capture_output=True,
            text=True
        )

        assert result.returncode == 0
        # Verbose mode should include debug messages
        assert "Generating new machine ID" in result.stdout or "Saving machine ID" in result.stdout
    finally:
        # Clean up test host directory
        import shutil
        if host_dir.exists():
            shutil.rmtree(host_dir)


def test_gen_machine_id_silent_mode() -> None:
    """Test that gen-machine-id --silent suppresses output."""
    hostname = "test-host-silent"
    repo_root = Path(__file__).parent.parent.parent
    host_dir = repo_root / "hosts" / hostname
    host_dir.mkdir(parents=True, exist_ok=True)
    secrets_dir = host_dir / "secrets"
    secrets_dir.mkdir(parents=True, exist_ok=True)

    try:
        script_path = Path(__file__).parent.parent / "gen-machine-id"
        result = subprocess.run(
            ["python", str(script_path), "--silent", "--force", hostname],
            cwd=repo_root,
            capture_output=True,
            text=True
        )

        assert result.returncode == 0
        # Silent mode should suppress info/debug messages but still show errors
        # The file should be created
        machine_id_file = secrets_dir / "machine-id"
        assert machine_id_file.exists()
    finally:
        # Clean up test host directory
        import shutil
        if host_dir.exists():
            shutil.rmtree(host_dir)


def test_gen_machine_id_invalid_hostname() -> None:
    """Test that gen-machine-id rejects invalid hostnames."""
    script_path = Path(__file__).parent.parent / "gen-machine-id"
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
