# Nushell Code Guide for mgk-fleet

This document outlines the coding standards and best practices for writing Nushell scripts within the `mgk-fleet` project. Adhering to these guidelines ensures consistency, readability, maintainability, and robustness across all our Nushell scripts, especially those transitioning from Bash in the `bin/` directory.

## 1. General Principles

*   **Shebang:** All Nushell scripts must start with `#!/usr/bin/env nu`.
*   **Structured Data First:** Embrace Nushell's core philosophy of structured data. Prefer piping structured data (records, tables, lists) between commands over string parsing where possible. Convert raw text output from external commands to structured data (e.g., `from json`, `lines`, `split row`) as early as possible in the pipeline.
*   **Early Exit:** Use `exit 1` or `error` for explicit failure conditions. Nushell's default error handling for pipelines is generally robust, but explicit exits improve clarity for critical failures.
*   **Readability:** Prioritize human readability. Use blank lines to separate logical blocks of code. Strive for reasonable line lengths.
*   **Comments:** Use `#` for single-line comments. Explain *why* a piece of code exists, especially for complex transformations, non-obvious logic, or design decisions.

## 2. Script Structure

*   **Clear Entry Point (`main` function):** Every standalone Nushell script should define a `def "main" [] { ... }` or `def "main" [args] { ... }` function as its primary entry point.
*   **Helper Functions:** Break down complex logic into smaller, well-named helper functions (`def "my_helper_function" [] { ... }`).
*   **Configuration Values:** Define script-specific configuration values using `let` for immutable values or simple `def` functions at the top of the script for easy modification.

## 3. Naming Conventions

*   **Filenames:** Use `kebab-case` for script filenames (e.g., `my-script.nu`).
*   **Functions & Variables (inside scripts):** Use `snake_case` for function names and variable names (e.g., `my_function`, `my_variable`).
*   **Local Scope Prefix:**
    *   Prefix functions and variables that are internal to a script (not intended to be exported from a module) with a single underscore (e.g., `def "_script_local_function"`, `let _script_local_variable = "value"`).
    *   Prefix variables that are local to a single function with two underscores (e.g., `let __function_local_variable = "value"`).
*   **Variable Case:**
    *   Use `lowercase_snake_case` for script-internal variables.
    *   Use `UPPERCASE_SNAKE_CASE` for environment variables (e.g., `$env.PATH`, `$env.HOME`).

## 4. Data Handling

*   **Manipulate by Name, Not Position:** When processing structured data (tables, records), prefer accessing fields by their name (e.g., `$data.column_name`) rather than by positional index, to improve robustness and readability.
*   **Avoid Raw `grep`/`awk`/`sed` where possible:** Leverage Nushell's built-in commands like `where`, `select`, `get`, `sort-by`, `each` for data manipulation. If external text processing is unavoidable, convert to structured data as soon as possible.

## 5. External Command Interaction

*   **Explicit `external`:** Use `external my-command` when calling system binaries, especially if you need to capture their full output or exit code.
*   **`$env` for Environment Variables:** Use `$env.VAR_NAME` to access environment variables.
*   **Capture Exit Codes:** Check `$env.LAST_EXIT_CODE` (or `$?` which is an alias) immediately after running an external command to ensure it succeeded.
*   **Error Reporting:** Use Nushell's `print -e` or `error` command for error messages.

## 6. Output and User Interaction (The `_uwu` System)

*   **Mandatory `_uwu` System:** All Nushell scripts must utilize the `_uwu` module (located at `bin/functions/_uwu.nu`) for all console output. This ensures consistent, color-coded, and verbose messaging across the project.
*   **`uwu` Function:** Use `uwu "message"` or `uwu <level> "message"` for standard output.
    *   Levels: `1` (Error/Warning), `2` (Info - default), `3` (Debug).
*   **`uwu_np` Function:** Use `uwu_np "message"` or `uwu_np <level> "message"` for output without the `[UwU]:` prefix, emojis, or color.
*   **Verbosity Control:** Scripts must support `-v [num]` or `--verbose [num]` command-line options to set the global verbosity level using `uwu_set_verbosity`. Default verbosity should be `2` (Info).
*   **Silent Option:** All scripts must support a `-s` or `--silent` command-line option. When present, this option must set the `_uwu` verbosity level to `0` (silent) using `uwu_set_verbosity 0`, suppressing all `_uwu` output.
*   **Styling:** The `_uwu` module will handle all styling (colors, emojis, prefixes). Scripts should pass plain strings to `uwu` and `uwu_np`.

## 8. Linting and Code Quality

*   **`nu-check`:** All Nushell scripts must pass `nu-check` without warnings or errors. `nu-check` is a static analysis tool that helps enforce best practices and identify potential issues in Nushell code. It should be run regularly against all `.nu` files.

## 9. Modules and Reusability

*   **Shared Functions:** Place common, reusable functions in separate `.nu` files within a dedicated `lib/` or `functions/` directory (e.g., `bin/functions/fleet_utils.nu`).
*   **`use` for Importing:** Import modules and their functions using `use <path/to/module.nu>`. If importing from a relative path, use `use "./module.nu"` or `use "../module.nu"`.
*   **`export def` for Public Functions:** Functions intended for use by other scripts or modules should be defined with `export def`.
