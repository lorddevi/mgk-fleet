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

## 3. Naming Conventions

*   **Filenames:** Use `kebab-case` (e.g., `my-script`). For module files, see the **Modules and Reusability** section.
*   **Functions & Variables:** Use `snake_case` (e.g., `my_function`, `let my_variable`).
*   **Environment Variables:** Use `UPPERCASE_SNAKE_CASE` (e.g., `$env.MY_VAR`).

## 4. Modules and Reusability

### 4.1. The Law of Module Identity (Namespacing)

This is the most critical rule for creating reusable modules. The Nushell parser forbids a file from exporting a module or command that has the same name as the file itself.

*   **Recommended Pattern:** To create a namespace `foo`, name the implementation file `_foo.nu` and have it `export module foo { ... }`.

### 4.2. General Module Guidelines

*   **Shared Functions:** Place common, reusable functions in separate `.nu` files within `nu-bin/functions/`.
*   **`use` for Importing:** Import modules using the pattern `use _my-module.nu my-module`.

## 5. Configuration Files (NUON)

For scripts that require configuration, separate the config from the logic using NUON files.

*   **What is NUON?** NUON (Nushell Object Notation) is Nushell's native, human-friendly data format.
*   **Location:** Place configuration files next to the data they configure (e.g., `hosts/nixos-01/vbox-config.nuon`).
*   **Loading:** Load a NUON file using `let config = open my-config.nuon`.

### 5.1. The Treachery of Backslashes (NUON Escaping)

*   **Rule:** Any literal backslash `\` in a string must be escaped with another backslash. This is critical for Windows paths.
*   **Example:** `iso_path: 