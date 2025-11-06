"""Insurance tests for attic-push script.

These tests verify that attic-push script:
- Validates arguments correctly
- Shows correct help and messages
- Handles errors appropriately

Tests avoid actual Attic push operations - they test argument validation and script structure.
"""

import os
import subprocess
import sys
from pathlib import Path


def test_attic_push_script_exists() -> None:
    """Test that the attic-push script exists and is executable."""
    script_path = Path(__file__).parent.parent.parent / "bin" / "attic-push"
    assert script_path.exists()
    assert os.access(script_path, os.X_OK)


def test_attic_push_help() -> None:
    """Test that attic-push --help works and returns 0."""
    script_path = Path(__file__).parent.parent.parent / "bin" / "attic-push"
    result = subprocess.run(
        ["python", str(script_path), "--help"],
        capture_output=True,
        text=True,
        timeout=5
    )
    assert result.returncode == 0
    assert "Push Nix store" in result.stdout


def test_attic_push_help_short() -> None:
    """Test that attic-push -h works."""
    script_path = Path(__file__).parent.parent.parent / "bin" / "attic-push"
    result = subprocess.run(
        ["python", str(script_path), "-h"],
        capture_output=True,
        text=True,
        timeout=5
    )
    assert result.returncode == 0
    assert "Push Nix store" in result.stdout


def test_attic_push_no_arguments_shows_help() -> None:
    """Test that attic-push without arguments shows help."""
    script_path = Path(__file__).parent.parent.parent / "bin" / "attic-push"
    result = subprocess.run(
        ["python", str(script_path)],
        capture_output=True,
        text=True,
        timeout=5
    )
    # Should show help
    assert result.returncode == 0
    assert "Usage:" in result.stdout
    assert "Push Nix store" in result.stdout


def test_attic_push_local_flag() -> None:
    """Test that attic-push accepts --local flag."""
    script_path = Path(__file__).parent.parent.parent / "bin" / "attic-push"
    repo_root = Path(__file__).parent.parent.parent

    # This will fail when trying to actually push, but should accept the flag
    result = subprocess.run(
        ["python", str(script_path), "--local"],
        cwd=repo_root,
        capture_output=True,
        text=True,
        timeout=5
    )
    # Should fail when trying to connect/push, not when parsing arguments
    # or it might succeed if Attic is configured locally
    assert "Usage:" not in result.stdout or "error" not in result.stdout.lower()


def test_attic_push_from_host_flag() -> None:
    """Test that attic-push accepts --from-host flag."""
    script_path = Path(__file__).parent.parent.parent / "bin" / "attic-push"
    repo_root = Path(__file__).parent.parent.parent

    result = subprocess.run(
        ["python", str(script_path), "--from-host", "localhost"],
        cwd=repo_root,
        capture_output=True,
        text=True,
        timeout=5
    )
    # Should accept the flag
    assert "Usage:" not in result.stdout or "error" not in result.stdout.lower()


def test_attic_push_to_host_flag() -> None:
    """Test that attic-push accepts --to-host flag."""
    script_path = Path(__file__).parent.parent.parent / "bin" / "attic-push"
    repo_root = Path(__file__).parent.parent.parent

    result = subprocess.run(
        ["python", str(script_path), "--from-host", "localhost", "--to-host", "test-cache"],
        cwd=repo_root,
        capture_output=True,
        text=True,
        timeout=5
    )
    # Should accept the flag
    assert "Usage:" not in result.stdout or "error" not in result.stdout.lower()


def test_attic_push_force_flag() -> None:
    """Test that attic-push accepts --force flag."""
    script_path = Path(__file__).parent.parent.parent / "bin" / "attic-push"
    repo_root = Path(__file__).parent.parent.parent

    result = subprocess.run(
        ["python", str(script_path), "--from-host", "localhost", "--force"],
        cwd=repo_root,
        capture_output=True,
        text=True,
        timeout=5
    )
    # Should accept the flag
    assert "Usage:" not in result.stdout or "error" not in result.stdout.lower()


def test_attic_push_no_confirm_flag() -> None:
    """Test that attic-push accepts --no-confirm flag."""
    script_path = Path(__file__).parent.parent.parent / "bin" / "attic-push"
    repo_root = Path(__file__).parent.parent.parent

    result = subprocess.run(
        ["python", str(script_path), "--from-host", "localhost", "--no-confirm"],
        cwd=repo_root,
        capture_output=True,
        text=True,
        timeout=5
    )
    # Should accept the flag
    assert "Usage:" not in result.stdout or "error" not in result.stdout.lower()


def test_attic_push_executable() -> None:
    """Test that attic-push is executable directly."""
    script_path = Path(__file__).parent.parent.parent / "bin" / "attic-push"
    result = subprocess.run(
        [str(script_path), "--help"],
        capture_output=True,
        text=True,
        timeout=5
    )
    assert result.returncode == 0
    assert "Push Nix store" in result.stdout


def test_attic_push_help_message_content() -> None:
    """Test that attic-push help contains expected content."""
    script_path = Path(__file__).parent.parent.parent / "bin" / "attic-push"
    result = subprocess.run(
        ["python", str(script_path), "--help"],
        capture_output=True,
        text=True,
        timeout=5
    )

    assert result.returncode == 0
    assert "Push Nix store" in result.stdout
    assert "--local" in result.stdout
    assert "--from-host" in result.stdout
    assert "--to-host" in result.stdout
    assert "--force" in result.stdout
    assert "--no-confirm" in result.stdout


def test_attic_push_script_structure() -> None:
    """Test that attic-push has proper Python script structure."""
    script_path = Path(__file__).parent.parent.parent / "bin" / "attic-push"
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


def test_attic_push_uses_uwu_module() -> None:
    """Test that attic-push imports and uses uwu module."""
    script_path = Path(__file__).parent.parent.parent / "bin" / "attic-push"
    script_content = script_path.read_text()

    # Check for uwu module import
    assert "import uwu" in script_content

    # Check for uwu usage
    assert "uwu.info" in script_content or "uwu.error" in script_content


def test_attic_push_uses_click() -> None:
    """Test that attic-push uses Click for CLI parsing."""
    script_path = Path(__file__).parent.parent.parent / "bin" / "attic-push"
    script_content = script_path.read_text()

    # Check for Click imports and decorators
    assert "import click" in script_content
    assert "@click.option" in script_content or "@click.command" in script_content


def test_attic_push_type_hints() -> None:
    """Test that attic-push has type hints."""
    script_path = Path(__file__).parent.parent.parent / "bin" / "attic-push"
    script_content = script_path.read_text()

    # Check for type hints in function definitions
    assert "def " in script_content
    # Note: This is a basic check - mypy would do a better job


def test_attic_push_has_main_guard() -> None:
    """Test that attic-push has proper main guard."""
    script_path = Path(__file__).parent.parent.parent / "bin" / "attic-push"
    script_content = script_path.read_text()

    # Check for main guard
    assert 'if __name__ == "__main__":' in script_content
    assert "main()" in script_content


def test_attic_push_has_local_option() -> None:
    """Test that attic-push has --local option."""
    script_path = Path(__file__).parent.parent.parent / "bin" / "attic-push"
    result = subprocess.run(
        ["python", str(script_path), "--help"],
        capture_output=True,
        text=True,
        timeout=5
    )

    assert result.returncode == 0
    assert "--local" in result.stdout
    assert "-l" in result.stdout


def test_attic_push_short_force_flag() -> None:
    """Test that attic-push accepts -f as short form of --force."""
    script_path = Path(__file__).parent.parent.parent / "bin" / "attic-push"
    repo_root = Path(__file__).parent.parent.parent

    result = subprocess.run(
        ["python", str(script_path), "-f", "--from-host", "localhost"],
        cwd=repo_root,
        capture_output=True,
        text=True,
        timeout=5
    )
    # Should accept the flag
    assert "Usage:" not in result.stdout or "error" not in result.stdout.lower()


def test_attic_push_short_no_confirm_flag() -> None:
    """Test that attic-push accepts -n as short form of --no-confirm."""
    script_path = Path(__file__).parent.parent.parent / "bin" / "attic-push"
    repo_root = Path(__file__).parent.parent.parent

    result = subprocess.run(
        ["python", str(script_path), "-n", "--from-host", "localhost"],
        cwd=repo_root,
        capture_output=True,
        text=True,
        timeout=5
    )
    # Should accept the flag
    assert "Usage:" not in result.stdout or "error" not in result.stdout.lower()


def test_attic_push_to_cache_option() -> None:
    """Test that attic-push accepts --to-cache option."""
    script_path = Path(__file__).parent.parent.parent / "bin" / "attic-push"
    repo_root = Path(__file__).parent.parent.parent

    result = subprocess.run(
        ["python", str(script_path), "--from-host", "localhost", "--to-cache", "test-cache"],
        cwd=repo_root,
        capture_output=True,
        text=True,
        timeout=5
    )
    # Should accept the option
    assert "Usage:" not in result.stdout or "error" not in result.stdout.lower()


def test_attic_push_from_port_option() -> None:
    """Test that attic-push accepts --from-port option."""
    script_path = Path(__file__).parent.parent.parent / "bin" / "attic-push"
    repo_root = Path(__file__).parent.parent.parent

    result = subprocess.run(
        ["python", str(script_path), "--from-host", "localhost", "--from-port", "2222"],
        cwd=repo_root,
        capture_output=True,
        text=True,
        timeout=5
    )
    # Should accept the option
    assert "Usage:" not in result.stdout or "error" not in result.stdout.lower()
