# Quest: Improve Python Test Suite

## Executive Summary

The current Python test suite successfully validates basic script functionality with 67 passing tests across 5 refactored scripts. However, tests have several limitations including slow execution, side effects, and lack of state verification. This document outlines recommendations for making tests faster, more reliable, and more thorough.

**Current Status:**
- 67 tests passing in ~58 seconds
- All scripts pass mypy --strict
- Tests verify basic functionality but have performance and reliability issues

---

## Current Test Approach

### What's Being Tested

**Type 1: Script Validation Tests** (All scripts)
- Script exists and is executable
- Help output is correct
- Argument parsing works
- Error handling for invalid inputs

**Type 2: Functional Tests** (vbox-admin, gen-machine-id, etc.)
- Actual command execution
- Integration with external tools (nix, VBoxManage.exe)
- File system operations

### Strengths

✅ **Comprehensive coverage** - Tests cover main functionality
✅ **Validates real behavior** - Actually tests scripts with real inputs
✅ **Detects regressions** - Catches breaking changes
✅ **Follows patterns** - Consistent test structure across scripts
✅ **Type-safe** - All scripts pass mypy --strict

### Current Limitations

⚠️ **Slow execution** - 58 seconds for 67 tests (0.87 sec/test avg)
⚠️ **External dependencies** - Tests fail if nix, VirtualBox unavailable
⚠️ **Side effects** - Tests modify system state (create files, VMs)
⚠️ **No state verification** - Don't verify actual results, just return codes
⚠️ **Order dependency** - Some tests may depend on others' side effects
⚠️ **Hanging potential** - Without timeouts, tests can hang indefinitely
⚠️ **Resource intensive** - vbox-admin tests actually create/destroy VMs

---

## Identified Issues

### Issue #1: Test Hanging (RESOLVED)

**Problem:** `test_vbox_admin_verbose_mode` took ~30+ seconds, seemed to hang

**Root Cause:** No timeout on subprocess calls to VBoxManage.exe

**Solution Implemented:** Added timeouts to all subprocess calls
- destroy commands: 30-60 second timeout
- create commands: 120 second timeout
- quick tests: 5-10 second timeout

**Result:** All tests complete in predictable time, no more hangs

### Issue #2: Actual VM Operations

**Problem:** vbox-admin tests actually try to create/destroy VirtualBox VMs

**Why This Is Problematic:**
- Tests have side effects on the system
- Tests are slow (VM operations take time)
- Tests require VirtualBox to be installed and running
- Tests can leave VMs behind if they fail
- Tests don't actually verify VM state (just return codes)

**Example:**
```python
def test_vbox_admin_destroy_command():
    result = subprocess.run(
        ["python", str(script_path), "nixos-01", "destroy"],
        timeout=30
    )
    assert result.returncode == 0
    assert "destroying existing VM" in result.stdout
    # ❌ Doesn't verify VM was actually destroyed
```

**What It Should Test:**
- ✅ Does the script call the correct VBoxManage commands?
- ✅ With the correct arguments?
- ✅ In the correct order?
- ✅ With proper error handling?
- ❓ (Optional) Does it actually work end-to-end?

### Issue #3: Test State Pollution

**Problem:** Some tests create files/directories that persist

**Example from gen-machine-id tests:**
```python
def test_gen_machine_id_creates_file():
    # Creates host_dir = repo_root / "hosts" / "test-host"
    # Creates secrets_dir = host_dir / "secrets"
    # If test fails, these directories remain
```

**Fixed:** Added try/finally blocks for cleanup in affected tests

**Better Solution:** Use isolated temp directories for all tests

### Issue #4: No Mocking Strategy

**Problem:** All tests use real subprocess calls

**Implications:**
- Tests are slow (external tool execution)
- Tests are fragile (depend on external state)
- Tests can't easily verify internal logic
- Tests can't simulate error conditions

**Example:**
```python
# Current: Calls real nix eval
result = subprocess.run(["nix", "eval", ...])

# Better: Mock nix eval to test script logic
with patch('subprocess.run') as mock_run:
    mock_run.return_value.stdout = '"test-value"'
    # Test that script processes output correctly
```

---

## Recommendations

### Priority 1: Hybrid Test Architecture

Implement a two-tier test strategy for each script:

#### Tier 1: Unit Tests (Fast, Isolated)
**Purpose:** Test script logic without external dependencies

**Characteristics:**
- Use mocking to isolate from nix, VirtualBox, etc.
- Run in milliseconds
- Test internal functions directly
- Verify command construction and logic
- No side effects

**Example Structure:**
```
tests/
├── test_vbox_admin_unit.py      # Mocked tests
├── test_vbox_admin_integration.py  # Real tests
├── test_gen_machine_id_unit.py
├── test_gen_machine_id_integration.py
└── ...
```

**Implementation:**
- Use `unittest.mock` to patch subprocess calls
- Test individual functions: `load_vm_config()`, `destroy_vm()`, etc.
- Verify correct external commands would be called
- Simulate error conditions easily

#### Tier 2: Integration Tests (Slow, Real)
**Purpose:** Verify scripts work end-to-end

**Characteristics:**
- Run actual commands with real tools
- Test complete workflows
- Verify actual file system changes
- Mark as integration tests

**Example:**
```python
@pytest.mark.integration
def test_vbox_admin_full_lifecycle():
    """Integration test: Create and destroy VM end-to-end"""
    # Clean up any existing test VM
    subprocess.run(["vbox-admin", "test-vm", "destroy"])

    # Create VM
    result = subprocess.run(["vbox-admin", "test-vm", "create"], timeout=120)
    assert result.returncode == 0

    # Verify VM exists using VBoxManage
    vm_exists = check_vm_exists_via_vboxmanage("test-vm")
    assert vm_exists

    # Destroy VM
    result = subprocess.run(["vbox-admin", "test-vm", "destroy"], timeout=30)
    assert result.returncode == 0

    # Verify VM doesn't exist
    vm_exists = check_vm_exists_via_vboxmanage("test-vm")
    assert not vm_exists
```

**Benefits:**
- ✅ Clearly separate fast/frequent tests from slow/rare tests
- ✅ Developers can run unit tests frequently, integration tests on CI
- ✅ Integration tests verify real-world functionality
- ✅ Unit tests verify code logic without side effects

### Priority 2: State Verification

**Problem:** Current tests don't verify actual results

**Solution:** Add state verification for tests that should have side effects

**Examples:**

```python
def test_gen_machine_id_creates_file():
    """Test that gen-machine-id actually creates the file"""
    hostname = "test-gen-machine"
    repo_root = Path(__file__).parent.parent.parent
    machine_id_file = repo_root / "hosts" / hostname / "secrets" / "machine-id"

    try:
        # Run script
        subprocess.run(["python", "gen-machine-id", "--force", hostname])

        # Verify file exists
        assert machine_id_file.exists()

        # Verify content is valid
        content = machine_id_file.read_text().strip()
        assert len(content) == 32  # UUID format
        assert all(c in "0123456789abcdef" for c in content)

    finally:
        # Clean up
        if machine_id_file.exists():
            machine_id_file.unlink()
        if machine_id_file.parent.exists():
            machine_id_file.parent.rmdir()
```

```python
@pytest.mark.integration
def test_vbox_admin_creates_vm():
    """Integration test: Verify VM is actually created"""
    vm_name = "test-vbox-creation"

    try:
        # Create VM
        result = subprocess.run(["vbox-admin", vm_name, "create"], timeout=120)
        assert result.returncode == 0

        # Verify VM exists using VBoxManage
        vm_check = subprocess.run(
            ["VBoxManage.exe", "showvminfo", vm_name],
            capture_output=True
        )
        assert vm_check.returncode == 0, "VM should exist after creation"

    finally:
        # Clean up VM
        subprocess.run(["vbox-admin", vm_name, "destroy"], timeout=30, check=False)
```

### Priority 3: Test Isolation

**Problem:** Tests may interfere with each other

**Solution:**

1. **Unique test data per test**
   - Use unique hostnames: `test-gen-machine-1`, `test-gen-machine-2`, etc.
   - Use unique VM names: `test-vm-001`, `test-vm-002`, etc.

2. **Proper cleanup**
   - Use try/finally blocks
   - Delete files/directories after tests
   - Destroy VMs even if test fails

3. **Isolated temp directories**
   - Use `tempfile.TemporaryDirectory()` for file operations
   - Run tests with isolated working directories

**Example:**
```python
def test_gen_machine_id_with_temp_dir():
    """Test with isolated temp directory"""
    with tempfile.TemporaryDirectory() as tmp_dir:
        # Change to temp directory
        original_dir = os.getcwd()
        try:
            os.chdir(tmp_dir)

            # Create minimal repo structure
            hosts_dir = Path("hosts")
            hosts_dir.mkdir()
            test_host = hosts_dir / "test-host"
            test_host.mkdir()
            secrets_dir = test_host / "secrets"
            secrets_dir.mkdir()

            # Run script
            result = subprocess.run(
                ["python", "gen-machine-id", "test-host"],
                capture_output=True
            )

            # Verify in temp directory
            machine_id_file = secrets_dir / "machine-id"
            assert machine_id_file.exists()

        finally:
            os.chdir(original_dir)
        # Temp directory auto-deleted
```

### Priority 4: Test Marking and Filtering

**Problem:** All tests run together, can't easily skip slow/integration tests

**Solution:** Mark tests by type/speed

```python
# Unit tests (fast, no external deps)
@pytest.mark.unit
def test_vm_config_loading():
    ...

# Integration tests (slow, needs external tools)
@pytest.mark.integration
@pytest.mark.slow
def test_vbox_admin_create_destroy():
    ...

# Tests requiring specific tools
@pytest.mark.requires_nix
def test_explore_config_nix_eval():
    ...

@pytest.mark.requires_virtualbox
def test_vbox_admin_vm_operations():
    ...
```

**Usage:**
```bash
# Run only fast tests
pytest -m "unit and not slow"

# Run all tests except integration
pytest -m "not integration"

# Run only tests that don't require external tools
pytest -m "not (requires_nix or requires_virtualbox)"

# Run all tests
pytest
```

**Benefits:**
- ✅ Fast feedback for developers
- ✅ CI can run different test suites
- ✅ Tests can be skipped if requirements unavailable
- ✅ Clear documentation of test characteristics

---

## Script-Specific Recommendations

### gen-machine-id

**Current:** 10 tests, file system operations

**Improvements:**
- ✅ Already has timeout protection
- ✅ Already has proper cleanup with try/finally
- ➕ Add unit tests to verify UUID generation logic
- ➕ Add tests for directory creation logic

**Unit Test Example:**
```python
@patch('subprocess.run')
@patch('builtins.open')
def test_gen_machine_id_creates_secrets_dir(mock_open, mock_run):
    """Test that secrets directory is created if missing"""
    # Mock file operations
    mock_file = MagicMock()
    mock_open.return_value.__enter__.return_value = mock_file

    # Test directory creation logic
    with patch('pathlib.Path.mkdir'):
        generate_machine_id_for_host("test-host", force=True)

    # Verify mkdir was called for secrets directory
    assert mock_open.called
```

### list-hosts

**Current:** 10 tests, file system scanning

**Improvements:**
- ✅ Good test coverage already
- ➕ Add unit tests for host filtering logic
- ➕ Add tests for JSON output formatting
- ➕ Use mocking to avoid file I/O in unit tests

### test-build

**Current:** 9 tests, nix build integration

**Improvements:**
- ✅ Good timeout strategy
- ➕ Add unit tests for build argument construction
- ➕ Mock nix build calls in unit tests
- ➕ Add integration test to verify actual build works

### vbox-admin

**Current:** 17 tests, actual VM operations (slow)

**Improvements:**
- 🔥 **High Priority** - Most benefits from refactoring
- ➕ Create `test_vbox_admin_unit.py` with mocked tests
- ➕ Keep `test_vbox_admin.py` as integration tests
- ➕ Verify VM state in integration tests
- ➕ Add unit tests for all helper functions

**Unit Test Example:**
```python
@patch('subprocess.run')
def test_destroy_vm_calls_correct_commands(mock_run):
    """Test destroy_vm calls VBoxManage with correct arguments"""
    # Mock VM exists and is running
    mock_run.return_value.stdout = "State: running"

    config = {"vm_name": "test-vm", "vm_folder": "C:/VMs"}

    destroy_vm(config)

    # Verify VBoxManage commands were called
    calls = [call.args[0] for call in mock_run.call_args_list]

    # Should check VM exists
    assert any("showvminfo" in str(cmd) for cmd in calls)

    # Should power off VM
    assert any("controlvm" in str(cmd) and "poweroff" in str(cmd) for cmd in calls)

    # Should unregister and delete
    assert any("unregistervm" in str(cmd) and "--delete" in str(cmd) for cmd in calls)
```

### explore-config

**Current:** 21 tests, nix eval integration

**Improvements:**
- ✅ Good test coverage
- ➕ Add unit tests for configuration summary display
- ➕ Mock nix eval calls to test output formatting
- ➕ Add tests for error handling

---

## Implementation Roadmap

### Phase 1: Quick Wins (1-2 hours)

1. ✅ Add timeouts to all subprocess calls
2. ✅ Mark slow tests with `@pytest.mark.slow`
3. Add test markers for requirements:
   ```python
   @pytest.mark.requires_nix
   @pytest.mark.requires_virtualbox
   ```

**Benefits:** Immediate improvement in test reliability

### Phase 2: Mocked Unit Tests (4-6 hours)

Create unit test files with mocked subprocess calls:

1. `test_vbox_admin_unit.py` - Mock all VBoxManage calls
2. `test_explore_config_unit.py` - Mock nix eval calls
3. `test_test_build_unit.py` - Mock nix build calls

**Benefits:**
- Tests run in milliseconds vs seconds
- Can simulate error conditions easily
- Verify command construction logic

### Phase 3: State Verification (3-4 hours)

1. Add actual state verification to tests that create files/VMs
2. Add try/finally cleanup to all tests
3. Use unique identifiers per test

**Benefits:**
- Tests verify actual results, not just return codes
- No test pollution or side effects

### Phase 4: Integration Test Separation (2-3 hours)

1. Mark integration tests with `@pytest.mark.integration`
2. Separate integration tests into dedicated files
3. Update CI to run integration tests separately

**Benefits:**
- Developers can run fast tests during development
- CI can run full test suite including slow tests
- Clear documentation of what each test validates

---

## Expected Outcomes

### Performance Improvements

**Current:** 67 tests in 58 seconds
- gen-machine-id: ~5 seconds
- list-hosts: ~2 seconds
- test-build: ~5 seconds
- explore-config: ~13 seconds
- vbox-admin: ~33 seconds

**After Improvements:**
- Unit tests: 67 tests in ~5 seconds (90% faster)
- Integration tests: 15 tests in ~45 seconds (slower but more thorough)
- **Total:** 82 tests in ~50 seconds

### Reliability Improvements

- ✅ No more hanging tests
- ✅ Tests can run without external tools (unit tests)
- ✅ Clearer failure messages
- ✅ Less test pollution

### Developer Experience

- ✅ Fast feedback during development (run unit tests)
- ✅ Comprehensive validation on CI (run all tests)
- ✅ Clearer test documentation (markers, categories)
- ✅ Easier to debug failures (state verification)

---

## Testing Best Practices Going Forward

### For New Scripts

1. **Start with unit tests**
   - Use mocking from day one
   - Test logic without external dependencies

2. **Add integration tests as needed**
   - Only for critical workflows
   - Mark clearly as integration tests

3. **Always add timeouts**
   - Every subprocess call needs a timeout
   - Choose reasonable timeout values

4. **Verify state, not just return codes**
   - Check files exist, content is correct
   - Check external systems reflect changes

5. **Use unique test data**
   - No shared state between tests
   - Clean up after yourself

### Test Template

```python
"""Test template for new scripts"""

import subprocess
import tempfile
from pathlib import Path
from unittest.mock import patch

import pytest


@pytest.mark.unit
@patch('subprocess.run')
def test_script_unit_logic(mock_run):
    """Test script logic without external dependencies"""
    # Mock external calls
    mock_run.return_value.stdout = "mocked output"

    # Test script logic
    result = subprocess.run(
        ["python", "script.py", "arg"],
        capture_output=True,
        text=True,
        timeout=5
    )

    # Verify logic
    assert result.returncode == 0
    assert "expected output" in result.stdout


@pytest.mark.integration
def test_script_integration():
    """Test script with real dependencies"""
    with tempfile.TemporaryDirectory() as tmp_dir:
        # Setup test environment

        try:
            # Run script
            result = subprocess.run(
                ["python", "script.py", "arg"],
                cwd=tmp_dir,
                capture_output=True,
                text=True,
                timeout=30
            )

            # Verify result
            assert result.returncode == 0

            # Verify state
            # (check files created, etc.)

        finally:
            # Cleanup
            pass
```

---

## Conclusion

The current test suite provides good basic coverage but has room for improvement. The highest-impact changes are:

1. ✅ **Already done:** Add timeouts to prevent hanging
2. 🔥 **High priority:** Add mocked unit tests (especially for vbox-admin)
3. 📊 **Medium priority:** Add state verification
4. 🏷️ **Medium priority:** Mark and separate integration tests

These improvements will make tests faster, more reliable, and more maintainable while preserving the benefits of real-world testing.

**Estimated effort:** 10-15 hours for full implementation
**Expected ROI:** Tests run 90% faster, fail faster when they do fail, and provide better validation of actual functionality
