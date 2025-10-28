#!/usr/bin/env nu

# This script provides comprehensive tests for the uwu.nu module.

# --- SOURCE UWU NAMESPACE ---
# The `use` keyword imports the definitions from the module.
use "../functions/_uwu.nu" uwu

# --- MAIN TEST LOGIC ---
def "main" [] {
    uwu out "Starting comprehensive uwu function tests..."

    # Test 1: Default verbosity (Info level 2)
    uwu out-np "\n--- Running Test Block: Default Verbosity (Info Level 2) ---"
    uwu out "This is a default message (should be Info level)."
    uwu out 1 "This is an error message (should be shown)."
    uwu out 2 "This is an informational message (should be shown)."
    uwu out 3 "This is a debug message (should NOT be shown)."

    # Test 2: Setting verbosity to Debug (level 3)
    uwu out-np "\n--- Running Test Block: Setting Verbosity to Debug (Level 3) ---"
    uwu set_verbosity 3
    uwu out "This is a default message at debug verbosity (should be Info level)."
    uwu out 1 "This is an error message at debug verbosity (should be shown)."
    uwu out 2 "This is an informational message at debug verbosity (should be shown)."
    uwu out 3 "This is a debug message at debug verbosity (should be shown)."

    # Test 3: Setting verbosity to Error/Warning only (level 1)
    uwu out-np "\n--- Running Test Block: Setting Verbosity to Error/Warning Only (Level 1) ---"
    uwu set_verbosity 1
    uwu out "This is a default message at error/warning verbosity (should NOT be shown)."
    uwu out 1 "This is an error message at error/warning verbosity (should be shown)."
    uwu out 2 "This is an informational message at error/warning verbosity (should NOT be shown)."
    uwu out 3 "This is a debug message at error/warning verbosity (should NOT be shown)."

    # Test 4: Silent mode (level 0)
    uwu out-np "\n--- Running Test Block: Silent Mode (Level 0) ---"
    uwu set_verbosity 0
    uwu out "This is a default message in silent mode (should NOT be shown)."
    uwu out 1 "This is an error message in silent mode (should NOT be shown)."
    uwu out 2 "This is an informational message in silent mode (should NOT be shown)."
    uwu out 3 "This is a debug message in silent mode (should NOT be shown)."

    # Reset verbosity for final message
    uwu set_verbosity 2
    uwu out-np "\nAll uwu function tests completed."

    # Exit with 0 to indicate the test script itself ran successfully
    exit 0
}