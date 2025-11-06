## Sprint Change Proposal

**1. Issue Summary**

*   **Problem Statement:** The project's planning documents (PRD, epics, stories, architecture, UX specification) currently describe an installation process for the `arda` CLI (`arda init`) that is inconsistent with the user's desired approach, which is to emulate the `clan` CLI's `nix run` installation method.
*   **Context:** This discrepancy was discovered during a review of the project's documentation and a desire to align `arda` with the `clan` project's best practices, specifically regarding its elegant and reproducible installation mechanism.
*   **Evidence:** Multiple references to `arda init` as an installation or initialization command were found in `PRD.md`, `bmm-PRD-temp.md`, `architecture.md`, `epics.md`, `epic-1-context.md`, `solutioning-gate-check-report.md`, and `ux-design-specification.md`.

**2. Impact Analysis**

*   **Epic Impact:**
    *   The existing epics related to `arda`'s installation and initial project setup cannot be completed as originally planned due to the fundamental change in the desired installation method.
    *   A new epic, "Forge the Foundry" (Epic 9), has been introduced to address the critical need for a self-hosted, reproducible Forgejo instance to support the `clan`-like installation process.
    *   All existing epics will need to be reviewed for implicit or explicit dependencies on the `arda init` installation method. Epics related to `arda`'s initial setup will be directly affected.
    *   The order and priority of epics will change, with "Forge the Foundry" being prioritized to establish the necessary infrastructure. Epics related to `arda`'s installation and initial setup will be re-sequenced to occur *after* the Forgejo instance is operational and the `arda` repository is established within it.
*   **Story Impact:** Stories within Epic 1, particularly those related to CLI framework and installation, have been modified to remove references to `arda init` and incorporate the `clan`-like installation approach. New stories have been added under Epic 9 to detail the Forgejo setup.
*   **Artifact Conflicts:**
    *   `PRD.md` and `bmm-PRD-temp.md`: Conflicts in functional requirements and command hierarchy regarding installation.
    *   `architecture.md`: Conflicts in environment setup, CLI commands for Epic 1, and the overall setup process.
    *   `epics.md`: Conflicts in Story 1.2 and 1.3 acceptance criteria, and the absence of the "Forge the Foundry" epic.
    *   `epic-1-context.md`: Conflicts in core CLI interface and installation workflow.
    *   `solutioning-gate-check-report.md`: Conflicts in implementation entry points.
    *   `ux-design-specification.md`: Conflicts in primary commands and new user onboarding journey.
    *   `docs/stories/README.md`: Absence of the "Forge the Foundry" epic in the epic organization.
    *   `docs/sprint-status.yaml`: Absence of the "Forge the Foundry" epic and incorrect total epic/story counts.
*   **Technical Impact:** The change necessitates the implementation of a Forgejo instance, potentially involving NixOS VM definitions and Podman containerization, along with backup and restore mechanisms for its state. The `arda` CLI's initial setup will shift from a local `init` command to a `nix run` command interacting with a remote archive.

**3. Recommended Approach**

*   **Selected Approach:** A hybrid of Direct Adjustment and PRD MVP Review.
*   **Rationale:** This approach allows us to correct the course of the project by aligning the installation method with the user's vision while maintaining the overall project goals and scope. It addresses the critical need for a self-hosted source foundry and its integration, which is a foundational requirement for `arda`'s distribution model.

**4. Detailed Change Proposals**

The following documents have been updated:

*   **`PRD.md`**:
    *   Functional Requirement `FR001` updated to describe `clan`-inspired `nix run` installation from a remote archive.
    *   "Installation" commands in "Command Hierarchy & Navigation" updated to reflect `nix run` installation.
*   **`bmm-PRD-temp.md`**: (Identical changes as `PRD.md`)
    *   Functional Requirement `FR001` updated.
    *   "Installation" commands in "Command Hierarchy & Navigation" updated.
*   **`architecture.md`**:
    *   "Environment Setup" section updated to use `nix run` for initial configuration.
    *   "CLI Commands" for "Epic 1: Foundation & Project Infrastructure" updated to remove `arda install`, `arda init`, and `arda configure`.
    *   "Setup Process" section updated to use `nix run` for initial configuration.
*   **`epics.md`**:
    *   Story 1.2 acceptance criteria updated to remove `arda init` and its alias.
    *   Story 1.3 updated to reflect the `clan`-like `nix run` installation process and Forgejo integration.
    *   New "Epic 9: Forge the Foundry" added with 5 detailed stories covering Forgejo service definition, containerization, VM definition, state persistence, and `arda` repository creation.
*   **`epic-1-context.md`**:
    *   "Core CLI Interface" updated to remove `arda init` and `arda install`.
    *   "Installation Workflow" updated to replace "Key generation (age, sops)" with "Repository generation from remote archive (Forgejo)".
*   **`solutioning-gate-check-report.md`**:
    *   "Implementation Entry Points" section updated to reflect the `clan`-like `nix run` installation process.
*   **`ux-design-specification.md`**:
    *   "Primary Commands (Essential Workflows)" updated to describe `nix run` installation.
    *   "New User Onboarding - Journey: First-Time Installation" updated to reflect the `nix run` installation process.
*   **`docs/stories/README.md`**:
    *   "Epic 9: Forge the Foundry" added to the "Epic Organization" section.
*   **`docs/sprint-status.yaml`**:
    *   "Epic 9: Forge the Foundry" added to the `development_status` section.
    *   `SPRINT PLANNING SUMMARY` updated to reflect 9 epics and 85 stories.
    *   `IMPLEMENTATION SEQUENCE` updated to include Epic 9.

**5. Implementation Handoff**

*   **Development Team:**
    *   Implement the stories within the new "Forge the Foundry" epic (Epic 9). This includes defining the NixOS module for Forgejo, containerizing it with Podman, creating the Forgejo VM, and implementing backup/restore mechanisms for its state.
    *   Push the existing `mgk-fleet` code to the newly created `arda` repository on the Forgejo instance.
    *   Update the `mgk-fleet` project to use the Forgejo instance as its remote origin.
    *   Implement the `clan`-like `nix run` installation process for `arda`.
*   **Product Manager (Myself):**
    *   Ensure all project documentation (PRD, epics, stories, architecture, UX specification, sprint status, etc.) remains consistent with these changes.
    *   Facilitate communication and alignment between the development team and stakeholders regarding the new installation approach and Forgejo integration.