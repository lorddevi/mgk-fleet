# General Code Guide for mgk-fleet

This document outlines general coding principles and practices to be followed across the `mgk-fleet` project, regardless of the specific language or technology being used. Adhering to these guidelines ensures consistency, readability, maintainability, and collaboration within the project.

## 1. Readability and Clarity

*   **Descriptive Naming:** Use clear, descriptive names for variables, functions, files, and directories. Names should convey their purpose and intent without ambiguity. Avoid overly short or cryptic names.
*   **Consistent Formatting:** Maintain a consistent code formatting style throughout the project. This includes indentation, spacing, and line breaks. Automated formatters should be used where available (e.g., `alejandra` for Nix, `shellcheck` for Bash).
*   **Logical Grouping:** Organize code into logical blocks, separated by blank lines or comments, to improve readability and understanding of code flow.
*   **Avoid Redundancy (DRY):** Follow the "Don't Repeat Yourself" (DRY) principle. Abstract common logic into reusable functions, modules, or libraries to prevent duplication and simplify maintenance.

## 2. Modularity and Abstraction

*   **Single Responsibility Principle:** Each function, module, or component should have a single, well-defined responsibility. This makes code easier to understand, test, and modify.
*   **Small Functions/Modules:** Keep functions and modules small and focused. If a function becomes too large or complex, consider breaking it down into smaller, more manageable units.
*   **Clear Interfaces:** Define clear and stable interfaces for modules and functions. This promotes loose coupling and makes it easier to integrate different parts of the system.

## 3. Documentation and Comments

*   **Purposeful Comments:** Add comments to explain *why* a particular piece of code exists, especially for complex algorithms, unusual logic, or design decisions. Avoid commenting on *what* the code does if it's self-evident.
*   **High-Level Descriptions:** Provide high-level descriptions for files, modules, and major functions, explaining their overall purpose and how they fit into the project architecture.
*   **User-Oriented Documentation:** For user-facing scripts or tools, provide clear and concise help documentation that explains their usage, options, and expected behavior.

## 4. Error Handling and Robustness

*   **Anticipate Failures:** Design code to anticipate and gracefully handle potential errors, edge cases, and unexpected inputs.
*   **Informative Error Messages:** When errors occur, provide clear and informative error messages that help in diagnosing and resolving the issue.
*   **Validation:** Validate inputs and arguments to functions and scripts to prevent unexpected behavior and security vulnerabilities.

## 5. Project Structure and Hierarchy

The `mgk-fleet` project follows a specific hierarchical structure to organize its configurations, scripts, and modules. Understanding this structure is crucial for contributing effectively:

*   **`hosts/`**: Contains configurations specific to individual hosts in the fleet.
    *   `hosts/<hostname>/`: Host-specific configurations.
    *   `hosts/common/`: Static configurations shared across all hosts.
*   **`modules/`**: Houses reusable NixOS and Home Manager modules.
    *   `modules/home-manager/`: User-specific tooling and configurations.
        *   `modules/home-manager/common/`: Shared Home Manager configurations.
        *   `modules/home-manager/<user>/`: User-specific Home Manager configurations (e.g., `ld`).
    *   `modules/nixos/`: NixOS-specific configurations.
        *   `modules/nixos/profiles/`: Different types of profiles.
            *   `modules/nixos/profiles/common/`: Common configurations for all hosts.
            *   `modules/nixos/profiles/features/`: Configurations for basic NixOS features.
            *   `modules/nixos/profiles/services/`: Configurations for specific services (e.g., `attic-server`).
        *   `modules/nixos/roles/`: Higher-level, purpose-based abstractions that import profiles.
            *   `modules/nixos/roles/common.nix`: Common role for most hosts.
*   **`bin/`**: Contains user-facing scripts for project management and fleet operations.
    *   `bin/functions/`: Internal scripts and functions used by other scripts.
*   **`secrets/`**: Stores secrets used across multiple hosts (e.g., API keys).
*   **`lib/`**: Houses Nix utility functions and tooling.
*   **`overlays/`**: For Nix package overlays.
*   **`logs/`**: Intended for logging output.

## 6. Language-Specific Guidelines

For detailed guidelines pertaining to specific programming languages used in this project, please refer to the following documents:

*   **Nushell Language:** The `mgk-fleet` project is actively transitioning its administration and workflow scripts (`bin/` directory) to Nushell. Refer to the [Nushell Code Guide](code-guide-nushell.md) for specific conventions and best practices for writing Nushell scripts.
*   **Bash Scripting:** While new administration and workflow scripts should favor Nushell, Bash remains in use for specialized, low-level system scripts (e.g., those embedded in initrd images, or systemd one-shot scripts) where its ubiquity and POSIX compliance are crucial. Refer to the [Bash Code Guide](code-guide-bash.md) for specific conventions and best practices for writing Bash scripts in these contexts.
*   **Nix Language:** Refer to the [Nix Code Guide](code-guide-nix.md) for specific conventions and best practices for writing Nix configurations.
