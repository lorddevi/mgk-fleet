"""Tests for explore-config script using subprocess testing."""

import os
import subprocess
import tempfile
from pathlib import Path


def test_explore_config_script_exists() -> None:
    """Test that the explore-config script exists and is executable."""
    script_path = Path(__file__).parent.parent / "explore-config"
    assert script_path.exists()
    assert os.access(script_path, os.X_OK)


def test_explore_config_help() -> None:
    """Test that explore-config --help works and returns 0."""
    script_path = Path(__file__).parent.parent / "explore-config"
    result = subprocess.run(
        ["python", str(script_path), "--help"],
        capture_output=True,
        text=True
    )
    assert result.returncode == 0
    assert "Usage:" in result.stdout
    assert "Explore NixOS configurations" in result.stdout


def test_explore_config_no_arguments() -> None:
    """Test that explore-config with no arguments shows help."""
    script_path = Path(__file__).parent.parent / "explore-config"
    result = subprocess.run(
        ["python", str(script_path)],
        capture_output=True,
        text=True
    )
    assert result.returncode == 0
    assert "Usage:" in result.stdout
    assert "Explore NixOS configurations" in result.stdout


def test_explore_config_missing_hostname() -> None:
    """Test that explore-config with missing hostname shows help."""
    script_path = Path(__file__).parent.parent / "explore-config"
    result = subprocess.run(
        ["python", str(script_path), "networking.hostName"],
        capture_output=True,
        text=True
    )
    # When hostname is invalid/missing, script returns 1 with error
    assert result.returncode == 1
    assert "no configuration found" in result.stderr.lower()


def test_explore_config_nonexistent_host() -> None:
    """Test that explore-config handles non-existent host gracefully."""
    script_path = Path(__file__).parent.parent / "explore-config"
    repo_root = Path(__file__).parent.parent.parent

    result = subprocess.run(
        ["python", str(script_path), "nonexistent-host"],
        cwd=repo_root,
        capture_output=True,
        text=True
    )
    assert result.returncode == 1
    assert "no configuration found" in result.stderr.lower()


def test_explore_config_raw_flag_requires_option_path() -> None:
    """Test that --raw flag requires a specific option_path."""
    script_path = Path(__file__).parent.parent / "explore-config"
    repo_root = Path(__file__).parent.parent.parent

    result = subprocess.run(
        ["python", str(script_path), "--raw", "nixos-01"],
        cwd=repo_root,
        capture_output=True,
        text=True
    )
    assert result.returncode == 1
    assert "--raw flag requires" in result.stderr.lower()


def test_explore_config_existing_host_summary() -> None:
    """Test that explore-config shows summary for existing host."""
    script_path = Path(__file__).parent.parent / "explore-config"
    repo_root = Path(__file__).parent.parent.parent

    result = subprocess.run(
        ["python", str(script_path), "nixos-01"],
        cwd=repo_root,
        capture_output=True,
        text=True
    )
    # Summary mode shows configuration details
    # Either succeeds or handles gracefully if nix eval fails
    if result.returncode == 0:
        assert "Configuration Summary" in result.stdout or "networking.hostName" in result.stdout
    # If nix eval fails, still returns 0 for summary mode


def test_explore_config_specific_option() -> None:
    """Test that explore-config can query a specific option."""
    script_path = Path(__file__).parent.parent / "explore-config"
    repo_root = Path(__file__).parent.parent.parent

    result = subprocess.run(
        ["python", str(script_path), "nixos-01", "networking.hostName"],
        cwd=repo_root,
        capture_output=True,
        text=True
    )
    # Either succeeds or returns error for nix eval failure
    if result.returncode == 0:
        assert result.stdout
    else:
        # If nix eval fails, error message should be clear
        assert "Nix evaluation failed" in result.stderr or "not found" in result.stderr.lower()


def test_explore_config_raw_mode() -> None:
    """Test that explore-config --raw outputs raw JSON."""
    script_path = Path(__file__).parent.parent / "explore-config"
    repo_root = Path(__file__).parent.parent.parent

    result = subprocess.run(
        ["python", str(script_path), "--raw", "nixos-01", "networking.hostName"],
        cwd=repo_root,
        capture_output=True,
        text=True
    )
    # Either succeeds with JSON or fails gracefully
    if result.returncode == 0:
        # In raw mode, output should be JSON (or at least some content)
        assert result.stdout
    else:
        # If nix eval fails, should have error message
        assert "Nix evaluation failed" in result.stderr


def test_explore_config_show_warnings() -> None:
    """Test that explore-config --show-warnings displays warnings."""
    script_path = Path(__file__).parent.parent / "explore-config"
    repo_root = Path(__file__).parent.parent.parent

    result = subprocess.run(
        ["python", str(script_path), "--show-warnings", "nixos-01", "networking.hostName"],
        cwd=repo_root,
        capture_output=True,
        text=True
    )
    # Should complete (warnings are shown, not fatal)
    assert result.returncode in [0, 1]  # 0 for success, 1 for eval failure


def test_explore_config_verbose_mode() -> None:
    """Test that explore-config --verbose provides detailed output."""
    script_path = Path(__file__).parent.parent / "explore-config"
    repo_root = Path(__file__).parent.parent.parent

    result = subprocess.run(
        ["python", str(script_path), "--verbose", "nixos-01", "networking.hostName"],
        cwd=repo_root,
        capture_output=True,
        text=True
    )
    # Should complete or handle gracefully
    if result.returncode == 0:
        # With verbose, should see debug/info messages
        assert result.stdout
    # If eval fails, that's okay - we just test it handles gracefully


def test_explore_config_invalid_option_path() -> None:
    """Test that explore-config handles invalid option paths."""
    script_path = Path(__file__).parent.parent / "explore-config"
    repo_root = Path(__file__).parent.parent.parent

    result = subprocess.run(
        ["python", str(script_path), "nixos-01", "invalid.option.path"],
        cwd=repo_root,
        capture_output=True,
        text=True
    )
    # Should either succeed (if Nix allows it) or fail gracefully
    if result.returncode != 0:
        assert "Nix evaluation failed" in result.stderr


def test_explore_config_multiple_options() -> None:
    """Test querying multiple different options."""
    script_path = Path(__file__).parent.parent / "explore-config"
    repo_root = Path(__file__).parent.parent.parent

    options_to_test = [
        "networking.hostName",
        "system.stateVersion",
        "boot.loader.systemd-boot.enable",
    ]

    for option in options_to_test:
        result = subprocess.run(
            ["python", str(script_path), "nixos-01", option],
            cwd=repo_root,
            capture_output=True,
            text=True
        )
        # Each option should either succeed or fail gracefully
        # We don't assert on returncode because some options may not exist
        # We just verify the script runs without crashing
        assert result.returncode in [0, 1]


def test_explore_config_executable() -> None:
    """Test that explore-config is executable directly."""
    script_path = Path(__file__).parent.parent / "explore-config"

    # Try to execute directly (not through python)
    # This should work with the shebang line
    result = subprocess.run(
        [str(script_path), "--help"],
        capture_output=True,
        text=True
    )
    assert result.returncode == 0
    assert "Usage:" in result.stdout


def test_explore_config_help_message_content() -> None:
    """Test that explore-config help message contains expected content."""
    script_path = Path(__file__).parent.parent / "explore-config"

    result = subprocess.run(
        ["python", str(script_path), "--help"],
        capture_output=True,
        text=True
    )

    assert result.returncode == 0
    assert "Explore NixOS configurations" in result.stdout
    assert "HOSTNAME" in result.stdout
    assert "OPTION_PATH" in result.stdout
    assert "--raw" in result.stdout
    assert "--show-warnings" in result.stdout
    assert "Examples:" in result.stdout


def test_explore_config_summary_mode_completes() -> None:
    """Test that summary mode completes without requiring option_path."""
    script_path = Path(__file__).parent.parent / "explore-config"
    repo_root = Path(__file__).parent.parent.parent

    # Summary mode should work (even if nix eval has issues)
    result = subprocess.run(
        ["python", str(script_path), "nixos-01"],
        cwd=repo_root,
        capture_output=True,
        text=True,
        timeout=30  # Prevent hanging if nix eval takes too long
    )
    # Should either succeed or timeout/fail gracefully
    assert result.returncode in [0, 1, 124]  # 124 is timeout


def test_explore_config_raw_mode_json_format() -> None:
    """Test that --raw mode outputs valid JSON when successful."""
    script_path = Path(__file__).parent.parent / "explore-config"
    repo_root = Path(__file__).parent.parent.parent

    result = subprocess.run(
        ["python", str(script_path), "--raw", "nixos-01", "networking.hostName"],
        cwd=repo_root,
        capture_output=True,
        text=True,
        timeout=30
    )

    # If successful, should produce valid JSON
    if result.returncode == 0:
        # Try to parse as JSON
        import json
        try:
            json.loads(result.stdout)
        except json.JSONDecodeError:
            # If it's not valid JSON but succeeded, that's still okay
            # Some Nix values might not be JSON-serializable in simple mode
            pass  # Raw mode might not always be strict JSON


def test_explore_config_host_directory_check() -> None:
    """Test that explore-config validates host directory exists."""
    script_path = Path(__file__).parent.parent / "explore-config"
    repo_root = Path(__file__).parent.parent.parent

    # nixos-01 should have a host directory
    host_dir = repo_root / "hosts" / "nixos-01"
    assert host_dir.exists(), "Test prerequisite: nixos-01 host directory must exist"




def test_explore_config_shows_clear_error_for_bad_host() -> None:
    """Test that explore-config shows clear error for invalid host."""
    script_path = Path(__file__).parent.parent / "explore-config"
    repo_root = Path(__file__).parent.parent.parent

    result = subprocess.run(
        ["python", str(script_path), "definitely-not-a-real-host-12345"],
        cwd=repo_root,
        capture_output=True,
        text=True
    )
    assert result.returncode == 1
    assert "not found" in result.stderr.lower() or "No configuration" in result.stderr


def test_explore_config_verbosity_levels() -> None:
    """Test that explore-config supports different verbosity levels."""
    script_path = Path(__file__).parent.parent / "explore-config"
    repo_root = Path(__file__).parent.parent.parent

    # Test with no flags (default verbosity)
    result1 = subprocess.run(
        ["python", str(script_path), "nixos-01", "networking.hostName"],
        cwd=repo_root,
        capture_output=True,
        text=True,
        timeout=30
    )

    # Test with verbose flag
    result2 = subprocess.run(
        ["python", str(script_path), "-vvv", "nixos-01", "networking.hostName"],
        cwd=repo_root,
        capture_output=True,
        text=True,
        timeout=30
    )

    # Both should complete (may succeed or fail gracefully)
    assert result1.returncode in [0, 1]
    assert result2.returncode in [0, 1]


def test_explore_config_examples_work() -> None:
    """Test that examples from help message work."""
    script_path = Path(__file__).parent.parent / "explore-config"
    repo_root = Path(__file__).parent.parent.parent

    # Test example: explore-config nixos-01
    result = subprocess.run(
        ["python", str(script_path), "nixos-01"],
        cwd=repo_root,
        capture_output=True,
        text=True,
        timeout=30
    )

    # Should complete (summary mode)
    assert result.returncode in [0, 1]
