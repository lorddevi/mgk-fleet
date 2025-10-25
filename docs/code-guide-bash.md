# Bash Code Guide for mgk-fleet

This document outlines the coding standards and best practices for writing Bash scripts within the `mgk-fleet` project. Adhering to these guidelines ensures consistency, readability, maintainability, and robustness across all our shell scripts.

## 1. General Principles

*   **Shebang:** All Bash scripts must start with `#!/usr/bin/env bash`.
*   **Strict Mode:** Most scripts should begin with `set -eou pipefail` to ensure strict error handling:
    *   `set -e`: Exit immediately if a command exits with a non-zero status.
    *   `set -o nounset` (or `set -u`): Treat unset variables and parameters as an error.
    *   `set -o pipefail`: The return value of a pipeline is the status of the last command to exit with a non-zero status, or zero if all commands in the pipeline exit successfully.
*   **Readability:** Prioritize human readability. Use blank lines to separate logical blocks of code. Break long commands into multiple lines using backslashes (`\`) to maintain a line width of approximately 78 characters.

## 2. Script Structure

*   **Top-Level Comments:** Every script must begin with an in-depth description of its purpose, workflow, and problems it solves. This description is for developers.
*   **Functions for Tasks:** All significant tasks or steps within a script should be encapsulated in functions. The script's main logic should then call these functions in the correct order.
*   **Main Loop:** Scripts should have a `main` loop (or a `main` function) that orchestrates the execution of other functions. This `main` loop can contain script logic but should not perform actual tasks directly.

## 3. Naming Conventions

*   **Snake Case:** All functions and variables should follow `snake_case` (e.g., `my_variable_name`, `my_function_name`). This replaces the previous preference for `kebab-case` to avoid potential parsing issues in certain Bash contexts.
*   **Local Scope Prefix (Script-Specific):** Variables and functions that are local to a specific script (not intended for sourcing or external use) should be prefixed with a single hyphen (e.g., `_script-based-variable`, `_local-script-function`).
*   **Local Scope Prefix (Function-Specific):** Variables that are localized to a specific function should be prefixed with two hyphens (e.g., `__local-variable`).
*   **Lowercase:** All function names should be in lowercase.
*   **Environment Variables:** Environment variables (e.g., `PATH`, `HOME`) should be in uppercase.

## 4. Commenting

*   **Heavy Commenting:** Scripts, functions, and variables should be heavily commented.
*   **Explain the "Why":** Focus comments on explaining *why* a particular approach was taken, especially for complex, unusual, or non-obvious logic (e.g., handling `stderr` as `stdout`).
*   **Flow and Basics:** Include comments to explain the general flow of the code and the basic purpose of sections.

## 5. Output and User Interaction

*   **Custom Output Function (`_uwu`):** Instead of `echo`, use the custom `_uwu` function (sourced from `bin/functions/_uwu`) for all console output. This function provides standardized, color-coded, and emoji-rich messages based on verbosity levels.
    *   **Usage:** `_uwu <level> "<message>"` (e.g., `_uwu 2 "Starting script..."`)
    *   **Levels:** `1` (Error/Warning), `2` (Info - default), `3` (Debug).
*   **Verbosity Control:** Scripts should support `-v [num]` or `--verbose [num]` command-line options to set the verbosity level using `uwu_set_verbosity` (also sourced from `bin/functions/_uwu`). Default verbosity should be `2` (Info).
*   **Silent Option:** All scripts should support a `-s` or `--silent` command-line option. When present, this option must set the `_uwu` verbosity level to `0` (silent) using `uwu_set_verbosity 0`, suppressing all `_uwu` output.
*   **Help Page (`-h`, `--help`):** Every script must support `-h` and `--help` options to display a help page. This page should summarize the script's purpose for users.
*   **Destructive Actions Confirmation:** Scripts performing potentially destructive actions must ask for user confirmation. Provide a non-interactive option (`-y`, `--yes`) to automatically accept all confirmations. Confirmations should be positively worded (e.g., "This could be destructive. Are you sure you want to continue?").

## 6. Path Handling

*   **Location Independence:** Scripts must run correctly from any directory. Use a standard block at the top of scripts to define `SCRIPT_DIR` and `REPO_ROOT` to ensure correct path resolution:

    ```bash
    SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
    REPO_ROOT="$(dirname "$SCRIPT_DIR")"
    ```

## 7. Conditionals and Control Flow

*   **Double Square Brackets:** Prefer `[[ ... ]]` for conditionals over `[ ... ]`.
*   **`if`/`then` Placement:** Place `if` and `then` on the same line. Similarly, `for` and `do` should be on the same line. `else`, `elif`, `fi`, and `done` should be on their own lines.

    ```bash
    if [[ -f "$file" ]]; then
      # ...
    else
      # ...
    fi

    for item in "${list[@]}"; do
      # ...
    done
    ```

## 8. External Tooling and Utilities

*   **`shellcheck`:** All Bash scripts must pass `shellcheck` without warnings or errors. Suppress warnings with appropriate comments only when a suggestion is irrelevant or intentionally overridden.
*   **Sourcing Files with `shellcheck -x`:** When sourcing files, especially when the path is constructed using variables, `shellcheck -x` may fail to follow the sourced file, leading to SC1091 warnings or incomplete analysis. To ensure `shellcheck -x` can properly analyze sourced files, explicitly provide the path to the sourced file using a `shellcheck source` directive in a comment directly above the `source` command.

    For example, in `bin/functions/_uwu_test`, to correctly analyze `bin/functions/_uwu`:

    ```bash
    # --- SOURCE UWU FUNCTIONS ---
    # shellcheck source="bin/functions/_uwu"
    source "${SCRIPT_DIR}/_uwu"
    ```

    This allows `shellcheck -x` to correctly resolve and analyze the content of the sourced file, ensuring comprehensive static analysis. Note that to fully utilize this, `shellcheck` should be run with the `-P` flag pointing to the project root (e.g., `shellcheck -x -P $PROJECT_ROOT <script>`).
*   **`explore-config`:** When fetching settings from configured hosts, use `bin/explore-config` instead of parsing configuration files directly.
*   **`list-hosts`:** Use the `bin/list-hosts` script to list available hosts, rather than embedding host listing logic in individual scripts' help output.
*   **`fd` over `ls`/`find`:** Prefer `fd` for file system searches over `ls` or `find`.
*   **`rg` over `grep`:** Prefer `ripgrep` (`rg`) for searching file content over `grep`.
*   **Bash Built-ins:** Prefer Bash built-in commands over external utilities when possible for performance and reduced dependencies.

## 9. Error Reporting and Traps

*   **`_uwu_exit` Trap:** Implement a trap for `EXIT` in each script that sources `bin/functions/_uwu`. This trap should call the `_uwu_exit` function (defined in `bin/functions/_uwu`) to report the script's final exit status using the `_uwu` function.

    ```bash
    # Source the uwu functions
    source "$REPO_ROOT/bin/functions/_uwu"

    # Set the trap for exit status reporting
    trap '_uwu_exit' EXIT
    ```

## 10. Security and Best Practices

*   **Command Substitution:** Use `$(command)` instead of backticks `` `command` `` for clarity and easier nesting.
*   **Quoting:** Use single quotes (`'...'`) when no variable expansion is needed. Use double quotes (`"..."`) when variable expansion is required, but word splitting and globbing should be prevented.
*   **No Hardcoded Secrets:** Never hardcode sensitive information (passwords, API keys) directly in scripts.
*   **Input Validation:** Always validate user input and command-line arguments to prevent injection vulnerabilities and unexpected behavior.
