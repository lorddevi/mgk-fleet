# MGK Fleet: MVP Progress and Next Steps

## Current Status

The `mgk-fleet` project is well-structured, with a clear, modular design based on Nix Flakes. The `README.md` provides an excellent overview of the project's goals, which include declarative management, automated installation, and centralized fleet management.

**The `nix build` commands for both `nixos-01` and `orthanc` now complete successfully.** This means the NixOS configurations are valid and the project is ready for deployment testing.

## Immediate Goal: MVP

The MVP is defined as:

1.  Successfully building the NixOS configurations for `nixos-01` and `orthanc`.
2.  Successfully deploying the built configurations to both machines using `nixos-anywhere`, `disko`, and `deploy-rs`.

Achieving the MVP will validate the core infrastructure and allow us to move on to more complex configurations.

## Action Plan to Reach MVP

With the build errors resolved, the next steps are to test the deployment:

1.  **Test Deployment to `nixos-01` (VM):**
    *   Use `nixos-anywhere` to deploy the configuration to the `nixos-01` virtual machine.
    *   Verify that the machine boots and is accessible over the network.

2.  **Test Deployment to `orthanc` (Bare Metal):**
    *   After the successful VM deployment, repeat the process for the `orthanc` bare-metal machine.
    *   This will validate the `disko` configuration for the specific hardware of `orthanc`.

3.  **Confirm MVP Completion:**
    *   Once both machines are successfully deployed, the MVP is complete. The project will then be in a state where the configuration can be evolved and expanded upon.