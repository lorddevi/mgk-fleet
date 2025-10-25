# Nix Code Guide for mgk-fleet

This document outlines the coding standards and best practices for writing Nix configurations within the `mgk-fleet` project. Adhering to these guidelines ensures consistency, readability, maintainability, and robustness across all our Nix expressions.

## 1. Project Hierarchy and Organization

The `mgk-fleet` project adheres to a specific hierarchical structure for organizing Nix configurations. Understanding and respecting this structure is paramount for maintaining a coherent and scalable codebase.

*   **`hosts/`**: This directory is dedicated to host-specific configurations.
    *   `hosts/<hostname>/`: Contains Nix expressions unique to a particular host (e.g., `nixos-01`, `nix-cache`).
    *   `hosts/common/`: Houses static configuration files that are shared across all hosts. The `hosts/common/default.nix` file should primarily focus on importing other configuration files from within this directory.

*   **`modules/`**: This is where reusable NixOS and Home Manager modules reside.
    *   **`modules/home-manager/`**: Configurations related to user-specific tooling, workflows, and desktop environments.
        *   `modules/home-manager/common/`: Shared Home Manager configurations that apply to most users. Features useful to the `root` user should generally be placed here, unless they are specifically for `root`.
        *   `modules/home-manager/<user>/`: User-specific Home Manager configurations (e.g., `ld`, `root`). Configurations not useful to the `root` user typically go here for the main user.
    *   **`modules/nixos/`**: Configurations specific to NixOS system-level settings.
        *   `modules/nixos/profiles/`: Organizes different types of system profiles.
            *   `modules/nixos/profiles/common/`: Configurations common to all hosts, typically included in the `modules/nixos/roles/common.nix` file.
            *   `modules/nixos/profiles/features/`: Configurations for basic NixOS features or non-service-specific settings.
            *   `modules/nixos/profiles/services/`: Configurations for specific services (e.g., `postgresql-server`, `attic-server`, `nginx-server`).
        *   `modules/nixos/roles/`: Higher-level, purpose-based abstractions that compose profiles. Examples include `virtualization-server`, `container-server`, or `web-server`.

*   **`bin/`**: Contains user-facing scripts for project and fleet management. The `bin/functions/` subdirectory is for internal scripts and functions used by other scripts.

*   **`secrets/`**: Stores secrets that are shared across multiple hosts (e.g., Attic binary cache keys, LLM API keys).

*   **`lib/`**: This directory is for Nix utility functions and tooling. If similar logic appears in multiple configuration files, it should be abstracted into a function here for reuse.

*   **`overlays/`**: For custom Nix package overlays.

*   **`logs/`**: Intended for logging output from various processes.

## 2. Flake Best Practices

*   **Avoid Flake Helper Libraries:** For simple use cases, prefer plain Nix code and Nixpkgs library functions over helper libraries like `flake-utils` or `flake-parts` to minimize dependencies.
*   **Keep `flake.nix` Small:** The `flake.nix` file should be concise. Most Nix code should be moved into separate, imported files to prevent `flake.nix` from becoming unwieldy.
*   **Quote URLs:** Always wrap URLs in quotation marks (e.g., `"https://example.com"`).

## 3. Nix Language Constructs

*   **Avoid the `with` Keyword:** The `with` keyword can lead to name shadowing and make code harder to reason about. Instead, use `let inherit` expressions to bring specific attributes into scope.

    ❌ Bad:
    ```nix
    with pkgs; [ curl jq ]
    ```

    ✅ Good:
    ```nix
    let
      inherit (pkgs) curl jq;
    in [ curl jq ]
    ```

*   **Use `lib` Functions:** Leverage the utility functions provided by the Nixpkgs `lib` (e.g., `lib.filter`, `lib.mapAttrs`). These offer robust and standard solutions for common tasks.

## 4. Code Quality and Maintainability

*   **Don't Repeat Yourself (DRY):** Abstract duplicated logic into functions or shared expressions. The project's hierarchical structure is designed to facilitate this principle.
*   **Factor Out Common Code:** Extract shared Nix expressions, such as overrides or package sets, into separate files and import them where needed.
*   **Clear, Meaningful Names:** Use descriptive names for variables, functions, and attributes to convey their purpose and intent, reducing the need for excessive comments.
*   **Keep Functions Small:** Adhere to the single-responsibility principle. Functions should be small and focused, improving readability and testability.
*   **Comment Verbose:** Explain the *why* behind code, especially for complex or unusual logic. Also, include comments to explain the flow of the code and the general basics of what is being done at a given point.

## 5. Nix Tooling and Linting

*   **`alejandra` (Formatter):** All Nix configuration files should be formatted using `alejandra` to ensure consistent styling across the project. This tool helps maintain a uniform code appearance.
*   **`deadnix` (Orphaned Code Detector):** Regularly run `deadnix` against `flake.nix` to identify and remove orphaned or unused code.
*   **`statix` (Linter):** Strive to keep `statix` happy by addressing its suggestions and warnings. `statix` helps identify potential issues and enforce best practices in Nix expressions.
*   **`nixpkgs-hammering` (Package Linter):** If creating custom Nix packages, lint them with `nixpkgs-hammering` for opinionated Nixpkgs-specific checks.

## 6. Alejandra Style Guide

Our Nix code formatting is primarily governed by the `alejandra` formatter. Its mission is to produce a consistent style that is easy to read and produces clean diffs, often trading aggressive compactness for regularity and ease of modification.

For a comprehensive understanding of the specific formatting rules and stylistic choices enforced by `alejandra`, please refer to the official [Alejandra Style Guide](code-guide-alejandra-nix.md).
