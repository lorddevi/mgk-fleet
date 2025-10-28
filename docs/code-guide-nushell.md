# Nushell Code Guide for mgk-fleet

This document outlines the coding standards and best practices for writing Nushell scripts within the `mgk-fleet` project. Adhering to these guidelines ensures consistency, readability, maintainability, and robustness.

## 1. General Principles

*   **Shebang:** All executable Nushell scripts must start with `#!/usr/bin/env nu`.
*   **Immutability First:** Prefer immutable data structures. Use `let` for variables that will not be reassigned. Use `mut` only when a variable's value truly needs to change within a scope.
*   **Pipeline-Oriented:** Embrace Nushell's core philosophy. **Prefer the pipeline style (`$var | command`) over passing variables as arguments (`command $var`)**. This is often more idiomatic, readable, and can avoid parsing issues.
*   **Early Exit:** Use `exit 1` or `error make { ... }` for explicit failure conditions.
*   **Readability:** Prioritize human readability. Use blank lines to separate logical blocks of code.
*   **Comments:** Use `#` for single-line comments. Explain the *why*, not the *what*.

## 2. Script and Module Structure

*   **Clear Entry Point:** Executable scripts should have a `def main [...] { ... }` entry point.
*   **Hallowed Ground (Module Scope):** The top level of a module file is reserved for declarations only: `def`, `export def`, `const`, `use`, and `module`. **No imperative logic (e.g., `if`, loops, or variable assignments) is permitted at the top level.** All logic must be contained within function definitions.
*   **`let` vs. `mut`:**
    *   `let` creates an **immutable** variable that **must** be initialized at the time of declaration.
    *   `mut` creates a **mutable** variable that can be reassigned later. Use it sparingly.

## 3. Naming Conventions

*   **Filenames:** Use `kebab-case` (e.g., `my-script`). For module files, see the **Modules and Reusability** section.
*   **Functions & Variables:** Use `snake_case` (e.g., `my_function`, `let my_variable`).
*   **Environment Variables:** Use `UPPERCASE_SNAKE_CASE` (e.g., `$env.MY_VAR`).

## 4. Modules and Reusability

### 4.1. The Law of Module Identity (Namespacing)

This is the most critical rule for creating reusable modules. The Nushell parser forbids a file from exporting a module or command that has the same name as the file itself.

*   **The Problem:** A file named `foo.nu` **cannot** contain `export module foo` or `export def foo`.
*   **The Solution:** To create a namespace `foo`, the implementation file **must** have a different name. The convention is to use a leading underscore.

*   **Recommended Pattern:**
    1.  Create the implementation file, naming it with a leading underscore (e.g., `_foo.nu`).
    2.  Inside `_foo.nu`, define and export a module with the desired public name: `export module foo { ... }`.
    3.  Place all your public functions (`export def bar`) inside that module block.
    4.  In another script, import the module: `use _foo.nu foo`.
    5.  Call the commands using the namespace: `foo bar`.

### 4.2. General Module Guidelines

*   **Shared Functions:** Place common, reusable functions in separate `.nu` files within `nu-bin/functions/`.
*   **`use` for Importing:** Import modules and their functions using `use <path/to/module.nu>`. If you followed the namespacing pattern, you will also add the module name: `use _my-module.nu my-module`.
*   **`export def` for Public Functions:** Functions intended for use by other scripts or modules should be defined with `export def` from within their parent module.

## 5. Configuration Files (NUON)

For scripts that require configuration, separate the config from the logic using NUON files.

*   **What is NUON?** NUON (Nushell Object Notation) is Nushell's native data format. It is a human-friendly superset of JSON that allows comments and has less strict syntax.
*   **Location:** Place configuration files next to the data or host they configure (e.g., `hosts/nixos-01/vbox-config.nuon`).
*   **Loading:** Load a NUON file into a variable using `let config = open my-config.nuon`.

### 5.1. The Treachery of Backslashes (NUON Escaping)

NUON files follow the same string escaping rules as Nushell scripts. This is a common pitfall.

*   **Rule:** Any literal backslash `\` in a string must be escaped with another backslash.
*   **Example (Windows Paths):**
    *   **WRONG:** `iso_path: "C:\Users\MyUser\image.iso"`
    *   **RIGHT:** `iso_path: "C:\\\\Users\\\\MyUser\\\\image.iso"`

## 6. Critical Lessons & Best Practices

This section contains hard-won lessons from refactoring efforts. Adhere to them strictly to avoid common pitfalls.

### 6.1. Forcing Evaluation with Parentheses (Subexpressions)

A pipeline cannot be used directly as an argument to a command. It must be evaluated first.

*   **The Problem:** The parser sees `my-command [...] | str join` as `my-command` being called with two arguments: a list and a pipeline. This will fail.
*   **The Solution:** Wrap the pipeline in parentheses `()` to create a **subexpression**. This forces Nushell to evaluate the pipeline first, then pass its single result as the argument to the command.
*   **Example:**
    *   **WRONG:** `uwu out 2 ["Hello ", $name] | str join`
    *   **RIGHT:** `uwu out 2 (["Hello ", $name] | str join)`

### 6.2. The Perils of String Construction

*   **Primary Rule:** To build complex strings, **create a list of components and pipe it to `| str join` inside a subexpression**. This is the most robust and recommended method.

### 6.3. State Management is Not Simple

*   **`$env` is not persistent:** Changes to `$env` variables in one script execution **will not** be seen by another, separate `nu` execution.
*   **`$env.config` is not a scratchpad:** You cannot add new, arbitrary fields to the `$env.config` record.
*   **Last Resort (File-Based State):** For simple state that must persist across separate script calls, the most reliable method is a temporary file.

### 6.4. Flexible Function Arguments

*   **Rule:** For functions that need to accept a variable number or type of arguments, define the signature as `[...params: any]` and parse the `$params` list manually.

### 6.5. Common Idioms

*   **Checking File Existence:** `if ('/path/to/file' | path exists) { ... }`
*   **`match` over `switch`:** Use `match` for control flow based on value.

## 7. Output and User Interaction (The `uwu` System)

*   **Mandatory `uwu` System:** All scripts must use the `uwu` module (from `nu-bin/functions/_uwu.nu`) for all console output. To use it, import with `use _uwu.nu uwu`.
*   **Verbosity Control:** Scripts must support `-v <level>` / `--verbose <level>` and `-s` / `--silent` flags to control the verbosity via the `uwu set_verbosity` function.

## 8. Linting and Code Quality

*   **`nu-check`:** While useful, our execution environment has shown that `nu-check` can be difficult to invoke correctly. Direct execution and debugging remain the primary methods for validation. When possible, run `nu-check` locally.