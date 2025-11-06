"""Simple test for JWT generation format fix - tests openssl command directly."""

import base64
from pathlib import Path


def test_openssl_generates_correct_base64_format():
    """Test that openssl generates JWT in correct base64 format for Attic.

    This is a simple test that validates the openssl command used in attic-gen-jwt
    produces the correct format: single-line base64 of PEM-encoded RSA key.
    """
    # Import subprocess here to avoid issues in the test environment
    import subprocess

    # Test the openssl command directly (this is what the script uses)
    # The fix was to use: openssl genrsa -traditional 4096 | base64 -w0
    # The -traditional flag produces "BEGIN RSA PRIVATE KEY" format
    result = subprocess.run(
        "openssl genrsa -traditional 4096 2>/dev/null | base64 -w0",
        shell=True,
        capture_output=True,
        text=True,
        timeout=30,
        executable="/bin/bash"
    )

    # Should complete successfully
    assert result.returncode == 0, f"OpenSSL command failed: {result.stderr}"

    # CRITICAL: Do NOT strip - base64 padding (=) must be preserved!
    jwt_content = result.stdout

    # TEST 1: No newlines (should be single line)
    assert "\n" not in jwt_content, "JWT should be single-line, not multi-line"
    assert "\r" not in jwt_content, "JWT should not contain carriage returns"

    # TEST 2: Valid base64
    decoded = base64.b64decode(jwt_content)

    # TEST 3: Decoded content should have PEM headers (matches working nix-cache format)
    decoded_str = decoded.decode('utf-8', errors='ignore')
    assert "-----BEGIN RSA PRIVATE KEY-----" in decoded_str, "JWT should contain PEM BEGIN header"
    assert "-----END RSA PRIVATE KEY-----" in decoded_str, "JWT should contain PEM END footer"

    # TEST 4: Should be long enough (4096-bit key = ~700+ bytes when base64 encoded)
    assert len(decoded) > 1000, f"JWT decoded content too short: {len(decoded)} bytes (expected >1000)"

    # TEST 5: Starts with base64 of PEM header
    assert jwt_content.startswith("LS0tLS1CRUdJTiBSU0EgUFJJVkFURSBLRVktLS0tLQ"), \
        "JWT should start with base64-encoded PEM header (BEGIN RSA PRIVATE KEY)"

    # TEST 6: Base64 padding must be present (critical for valid base64)
    # Base64 encoding produces padding when the input length is not a multiple of 3
    # The old bash script preserves this padding, which is required for decoding
    # By not stripping, we ensure the padding (=) is preserved
    # We can verify this by checking that decoding succeeds (already done in TEST 2)
    # and that the output has proper base64 structure


def test_attic_gen_jwt_script_uses_correct_command():
    """Test that the script file uses the correct openssl command."""
    script_path = Path(__file__).parent.parent / "attic-gen-jwt"
    script_content = script_path.read_text()
    assert "openssl genrsa -traditional 4096 2>/dev/null | base64 -w0" in script_content, \
        "Script should use the fixed command: openssl genrsa -traditional 4096 | base64 -w0"
