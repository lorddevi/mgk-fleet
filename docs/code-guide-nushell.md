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
*   **Example:** `iso_path: "C:\\Users\\MyUser\\image.iso"

## 6. Advanced Lessons & Best Practices

This section contains hard-won lessons from refactoring efforts. Adhere to them strictly to avoid common pitfalls.

### 6.1. `const` is for Parse-Time Literals Only

The `const` keyword is for values that are known when the script is first parsed. It **cannot** be used for values generated at runtime.

*   **The Problem:** `const MY_PATH = $env.PWD` will fail because `$env.PWD` is only known when the script is run.
*   **The Solution:** For variables that are set once at runtime, use `let`. `let MY_PATH = $env.PWD` is the correct pattern.

### 6.2. The Scoping Nightmare: Subexpressions and Closures

This is the most common and frustrating source of `variable not found` errors. Variables defined with `let` or as function parameters are often **not visible** inside a subexpression `()` or a closure `{}` on a subsequent line.

*   **Guideline 1: Avoid unnecessary parentheses.** A common trap is to wrap a pipeline in parentheses when assigning it to a variable.
    *   **WRONG:** `let my_list = (ls | get name)`
    *   **RIGHT:** `let my_list = ls | get name`
*   **Guideline 2: Avoid passing variables into subexpressions.**
    *   **WRONG:** `ls ($my_path | path join "subdir")`
    *   **RIGHT:** `let full_path = ($my_path | path join "subdir"); ls $full_path`
*   **Guideline 3: Be wary of closures.** The `each` command uses a closure. A variable defined outside may not be visible inside.
    *   **WRONG:** `let prefix = "file_"; $files | each { |it| $"($prefix)($it)" }`
    *   **RIGHT (Option A - Pass as parameter):** `$files | each { |it| $"($prefix)($it)" }` (This only works if the variable is in the pipeline).
    *   **RIGHT (Option B - Use a `for` loop):** `for file in $files { $"($prefix)($file)" }` (A `for` loop has more predictable scoping).

### 6.3. Streaming vs. Capturing Command Output

You must choose how to handle the output of external commands.

*   **To Capture (for processing):** If you need to capture the output of a command into a variable to inspect it, pipe it to `| complete`. This will wait for the command to finish and store its stdout, stderr, and exit code in a record. The command's output will **not** be shown to the user in real-time.
    *   **Pattern:** `let result = (my-command | complete)`
*   **To Stream (for visibility):** If you need the user to see the output of a long-running command (like a build) in real-time, you **must** wrap it in a `do` block. Afterward, you can check `$env.LAST_EXIT_CODE` to determine if it succeeded.
    *   **Pattern:** `do { my-command }; if $env.LAST_EXIT_CODE == 0 { ... }`

### 6.4. The Two Faces of `--help`

Nushell presents two ways of handling help messages.

*   **Automatic Help:** If your `main` function has a signature with types and descriptions, Nushell will automatically generate a help message when the script is run with `--help`. This is convenient but includes an "Input/output types" table which may be undesirable.
*   **Custom Help:** For full control, define a `const HELP_MSG = """...""".
    *   **CRITICAL:** This constant must be a **non-interpolated** string (`"""`, not `$"..."`) and cannot contain special characters like `()<>` that might be interpreted by the parser.
    *   Dynamic content (like listing available hosts) must be generated by a separate function and printed *after* the static `HELP_MSG`.